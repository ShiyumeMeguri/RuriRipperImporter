"""A clip as the performance of one rig: a SkelAnimation layer of its own.

The statement hands a clip over already re-anchored onto the rig's joint paths and, for a muscle-encoded clip,
solved into ordinary bone curves -- in the source engine's own axes, as every animation curve is. This samples
those curves at the clip's rate, carries each key through the target basis' reflection, and writes the joints the clip
moves as time samples, each beside its source path as the skeleton states it. Joints it does not mention keep their rest.
"""

from __future__ import annotations

import re
import types
import zlib

import numpy as np
from pxr import Gf, Sdf, Usd, UsdSkel, Vt

from .. import statement as kernel_statement
from . import records, stages
from .names import Namer, identifier

#: The rate a clip is sampled at when it states none.
ANIMATION_KIND = "animation"
DEFAULT_RATE = 30.0

#: How blend shape curves are named in a clip, and what their weight is measured in against the target's.
BLEND_SHAPE_PREFIX = "blendShape."
BLEND_SHAPE_UNIT = 100.0

#: The class id of a humanoid animator: its float curves are muscles, which the statement solves into bone curves.
ANIMATOR_CLASS_ID = 95

#: The child of a clip's prim that states the curves driving a property of a component or an object.
PROPERTY_CURVES = "PropertyCurves"
#: The child of a clip's prim that holds its named float curves (UE FFloatCurve, AnimCurveTypes.h:218): the Animator curves of the
#: source, each by its binding attribute, the CRC32 of the name the game reads it by (UnitySource :6696301), and a display label.
NAMED_CURVES = "Curves"
#: The name AssetRipper gives an engine curve whose hash reverses to no field (AnimationClipConverter.cs:510): the hash is its attribute.
HASHED_ATTRIBUTE = re.compile(r"^typetree_0x([0-9A-Fa-f]{1,8})_")

#: The child of a clip's prim that states the animation events the source puts on the clip.
EVENTS = "Events"


def _reflection():
    """The basis' reflection as a 3x3, and the sign a quaternion's vector part takes crossing it."""
    matrix = np.asarray(kernel_statement.basis(kernel_statement.USD)["matrix"])[:3, :3]
    return matrix, (-1.0 if np.linalg.det(matrix) < 0 else 1.0)


def _quaternion_of_euler(degrees):
    """Quaternions (x, y, z, w) from Euler angles in the source engine's order: about z, then x, then y."""
    result = np.empty((len(degrees), 4))
    for index, (x, y, z) in enumerate(np.radians(degrees)):
        qx = (np.sin(x / 2), 0.0, 0.0, np.cos(x / 2))
        qy = (0.0, np.sin(y / 2), 0.0, np.cos(y / 2))
        qz = (0.0, 0.0, np.sin(z / 2), np.cos(z / 2))
        result[index] = _product(_product(qy, qx), qz)
    return result


def _product(left, right):
    lx, ly, lz, lw = left
    rx, ry, rz, rw = right
    return (lw * rx + lx * rw + ly * rz - lz * ry, lw * ry - lx * rz + ly * rw + lz * rx,
            lw * rz + lx * ry - ly * rx + lz * rw, lw * rw - lx * rx - ly * ry - lz * rz)


def _continuous(quaternions):
    """The same rotations with each one on the hemisphere of the one before, so interpolation takes the short way."""
    out = quaternions.copy()
    for index in range(1, len(out)):
        if np.dot(out[index], out[index - 1]) < 0:
            out[index] = -out[index]
    return out


def author(layer_path, name, rig, hierarchy, clip, owners=()):
    """Write ``clip`` as the performance of ``rig`` to ``layer_path``. Returns ``{"written", "unplaced", ...}``: whether a
    layer was written, how many of the clip's curves the layer cannot carry by kind (counted here rather than dropped silently),
    and when written the counts of what it moves. A transform curve that lands on no joint of the rig -- an object outside the rig,
    or the rig's own root -- is not one of these: it is stated among the property curves (``transform_curves`` counts its axes). The
    one that is one of these is a bone the solve of a muscle clip states for the avatar's skeleton that the rig has no node for: it
    drives nothing, so it is counted (``unplaced["solved:unmatched"]``) and not written.

    ``owners`` are the paths in the rig of the objects of the Animators that play the clip for this rig (empty for an Animator on
    the rig's root). A curve whose path is empty drives the object of the Animator that plays the clip, so it is anchored to each
    owner that is a joint of the rig, as every other curve is anchored onto the rig's paths: a transform curve moves that joint, a
    blend shape curve names it as its renderer, a property curve states it as its path; where an owner is the rig's root (an empty
    path) the curve stays as it is, a transform curve of the root among the property curves. The clip is a layer of this rig when
    some curve of it anchors by its own path, or when an owner of this rig is a joint of it and the clip has curves of an empty path:
    a joint's transform is the rig's, so a clip an Animator on a joint plays is the performance of that rig whatever its curves'
    paths."""
    matrix, vector_sign = _reflection()
    magnitude = np.abs(matrix)
    rate, duration, times = _sampling(clip)
    frames = len(times)
    joint_of_source = {source: joint for joint, source in enumerate(rig.sources)}
    homes = [owner for owner in dict.fromkeys(owners) if owner in joint_of_source]
    at_root = "" in owners
    moved = {}
    unplaced = {}
    loose = []
    own_transforms = []
    for kind in ("pos", "rot", "euler", "scale"):
        for channel in clip.of_kind(kind):
            joint = joint_of_source.get(channel.path)
            if joint is not None:
                moved.setdefault(joint, {})[kind] = channel.sample(times)
            elif not channel.path and homes:
                own_transforms.append(channel)
                if at_root:
                    loose.append(channel)
            elif channel.in_weights is None and channel.path:
                # A bone the solve of a muscle clip states for the avatar's skeleton and that is no node of this rig (the avatar maps a
                # finger the scene's prefab does not have): there is nothing for it to drive, so it is counted and not written.
                unplaced["solved:unmatched"] = unplaced.get("solved:unmatched", 0) + 1
            else:
                loose.append(channel)
    shapes = {}
    own_shapes = []
    for channel in clip.of_kind("float"):
        if not channel.attribute.startswith(BLEND_SHAPE_PREFIX):
            continue
        if channel.path in joint_of_source:
            shapes[(channel.path, channel.attribute[len(BLEND_SHAPE_PREFIX):])] = (
                channel.sample(times)[:, 0] / BLEND_SHAPE_UNIT)
        elif not channel.path and homes:
            own_shapes.append(channel)
        else:
            reason = "blend_shape:self" if not channel.path else "blend_shape:unmatched"
            unplaced[reason] = unplaced.get(reason, 0) + 1
    if not moved and not shapes and not (homes and (own_transforms or own_shapes)):
        if own_shapes:
            unplaced["blend_shape:self"] = unplaced.get("blend_shape:self", 0) + len(own_shapes)
        return {"written": False, "unplaced": unplaced, "transform_curves": 0}
    for channel in own_transforms:
        for owner in homes:
            curves = moved.setdefault(joint_of_source[owner], {})
            if channel.kind not in curves:
                curves[channel.kind] = channel.sample(times)
    for channel in own_shapes:
        for owner in homes:
            key = (owner, channel.attribute[len(BLEND_SHAPE_PREFIX):])
            if key not in shapes:
                shapes[key] = channel.sample(times)[:, 0] / BLEND_SHAPE_UNIT
    description = "Clip {0} on {1}".format(name, rig.sources[0] if rig.sources else "")
    stage, animation = _define(layer_path, description, name, clip, rate, frames, duration)
    joints = sorted(moved)
    animation.CreateJointsAttr(Vt.TokenArray([rig.tokens[joint] for joint in joints]))
    animation.GetPrim().CreateAttribute("Ruri:JointSourcePaths", Sdf.ValueTypeNames.StringArray, custom=True).Set(
        Vt.StringArray([rig.sources[joint] for joint in joints]))
    translations = animation.CreateTranslationsAttr()
    rotations = animation.CreateRotationsAttr()
    scales = animation.CreateScalesAttr()
    columns_t = np.empty((frames, len(joints), 3))
    columns_r = np.empty((frames, len(joints), 4))
    columns_s = np.empty((frames, len(joints), 3))
    for column, joint in enumerate(joints):
        position, rotation, scale = rig.poses[joint]
        curves = moved[joint]
        if "pos" in curves:
            columns_t[:, column] = curves["pos"] @ matrix.T
        else:
            columns_t[:, column] = position
        if "rot" in curves:
            quaternion = curves["rot"]
        elif "euler" in curves:
            quaternion = _quaternion_of_euler(curves["euler"])
        else:
            quaternion = None
        if quaternion is not None:
            quaternion = quaternion / np.maximum(np.linalg.norm(quaternion, axis=1, keepdims=True), 1e-12)
            converted = np.concatenate([vector_sign * (quaternion[:, :3] @ matrix.T), quaternion[:, 3:]], axis=1)
            columns_r[:, column] = _continuous(converted)
        else:
            columns_r[:, column] = rotation
        columns_s[:, column] = curves["scale"] @ magnitude.T if "scale" in curves else scale
    for frame in range(frames):
        code = Usd.TimeCode(frame)
        translations.Set(Vt.Vec3fArray.FromNumpy(np.ascontiguousarray(columns_t[frame], dtype=np.float32)), code)
        rotations.Set(Vt.QuatfArray([Gf.Quatf(float(w), Gf.Vec3f(float(x), float(y), float(z)))
                                     for x, y, z, w in columns_r[frame]]), code)
        scales.Set(Vt.Vec3hArray.FromNumpy(np.ascontiguousarray(columns_s[frame], dtype=np.float16)), code)
    _write_shapes(animation, shapes, frames)
    properties, transforms, unmapped = _write_property_curves(stage, animation, clip, loose, homes + [""] if at_root else homes)
    if unmapped:
        unplaced["property:engine"] = unmapped
    events = write_events(stage, animation.GetPrim(), clip.events)
    named = [_scalar_curve(channel, 0, _curve_identity(channel.attribute)) for channel in clip.of_kind("float")
             if channel.class_id == ANIMATOR_CLASS_ID and len(channel.times)]
    if named:
        records.attach(stage, animation.GetPrim(), NAMED_CURVES, {"Curves": named}, {"prims": 0, "attributes": 0})
    stage.GetRootLayer().Save()
    return {"written": True, "unplaced": unplaced, "joints": len(joints), "frames": frames, "blend_shapes": len(shapes),
            "named_curves": len(named),
            "rate": rate, "property_curves": properties, "transform_curves": transforms, "events": events,
            "anchored_to_owners": len(own_transforms) + len(own_shapes)}


def _define(layer_path, description, name, clip, rate, frames, duration):
    """The stage of a clip's layer and its SkelAnimation prim, with what every layer of a clip states: the clip's identity, loop flag
    and length."""
    stage = stages.create(layer_path, kernel_statement.USD, description)
    stage.SetTimeCodesPerSecond(rate)
    stage.SetStartTimeCode(0)
    stage.SetEndTimeCode(frames - 1)
    animation = UsdSkel.Animation.Define(stage, "/" + identifier(name))
    stage.SetDefaultPrim(animation.GetPrim())
    prim = animation.GetPrim()
    prim.CreateAttribute("Ruri:SourceName", Sdf.ValueTypeNames.String, custom=True).Set(clip.name)
    prim.CreateAttribute("Ruri:SourceKey", Sdf.ValueTypeNames.String, custom=True).Set(clip.key)
    prim.CreateAttribute("Ruri:ClipLoop", Sdf.ValueTypeNames.Bool, custom=True).Set(bool(clip.loop))
    prim.CreateAttribute("Ruri:ClipDuration", Sdf.ValueTypeNames.Double, custom=True).Set(float(duration))
    return stage, animation


def _sampling(clip):
    """``(rate, duration, times)``: the rate the clip is sampled at, its length and the sample times, the last being its end."""
    rate = clip.sample_rate or DEFAULT_RATE
    duration = clip.duration
    times = (np.minimum(np.arange(int(np.ceil(duration * rate)) + 1) / rate, duration) if duration > 0
             else np.zeros(1))
    return rate, duration, times


def _write_shapes(animation, shapes, frames):
    """The blend shape weights of ``shapes`` (``{(renderer path, shape name): weights per frame}``) on ``animation``: the
    USD arrays by unique token, and beside them the renderer path and the source's own name of each, which USD has no
    place for."""
    if not shapes:
        return
    names = Namer()
    keys = list(shapes)
    tokens = [names.claim("shapes", identifier(shape)) for _path, shape in keys]
    animation.CreateBlendShapesAttr(Vt.TokenArray(tokens))
    animation.GetPrim().CreateAttribute("Ruri:BlendShapePaths", Sdf.ValueTypeNames.StringArray, custom=True).Set(
        Vt.StringArray([path for path, _shape in keys]))
    animation.GetPrim().CreateAttribute("Ruri:BlendShapeSourceNames", Sdf.ValueTypeNames.StringArray, custom=True).Set(
        Vt.StringArray([shape for _path, shape in keys]))
    weights = animation.CreateBlendShapeWeightsAttr()
    stacked = np.stack([shapes[key] for key in keys], axis=1)
    for frame in range(frames):
        weights.Set(Vt.FloatArray.FromNumpy(np.ascontiguousarray(stacked[frame], dtype=np.float32)), Usd.TimeCode(frame))


#: What a curve no clip held -- the root's transform a humanoid solve states -- has where a clip's own curve states its own: keys that
#: are not weighted (mode 0, each handle a third of the way to the neighbouring key, the source engine's own default, with which a
#: weighted Bezier segment is exactly the cubic Hermite segment) and a clamp before the first key and after the last (2 in the source
#: engine's own value domain, how the importer samples such a curve).
UNHELD_WEIGHT = float(np.float32(1.0 / 3.0))
UNHELD_WEIGHTED_MODE = 0
UNHELD_WRAP_MODE = 2


def _curve_identity(attribute):
    """The binding attribute of an Animator curve and its label: the CRC32 of the name a string table gives it, or the hash its
    placeholder carries, labelled in hex."""
    hashed = HASHED_ATTRIBUTE.match(attribute)
    value = int(hashed.group(1), 16) if hashed else zlib.crc32(attribute.encode("utf-8"))
    return {"Attribute": value, "Name": "0x{0:08X}".format(value) if hashed else attribute}


def _scalar_curve(channel, column, curve):
    """The keys of one axis of ``channel`` as the members of ``curve``: times, values and both tangents of a cubic Hermite curve,
    unsampled, each key's in weight, out weight and weighted mode, and the curve's pre and post wrap mode -- the source's own, or for
    a curve no clip held (it states none) the unweighted, clamped statement of ``UNHELD_*``, so that every curve states all of them."""
    curve["PreWrapMode"] = UNHELD_WRAP_MODE if channel.pre_wrap_mode is None else channel.pre_wrap_mode
    curve["PostWrapMode"] = UNHELD_WRAP_MODE if channel.post_wrap_mode is None else channel.post_wrap_mode
    curve["Times"] = [float(value) for value in channel.times]
    curve["Values"] = [float(value) for value in channel.values[:, column]]
    curve["InSlopes"] = [float(value) for value in channel.in_slopes[:, column]]
    curve["OutSlopes"] = [float(value) for value in channel.out_slopes[:, column]]
    if channel.in_weights is not None:
        curve["InWeights"] = [float(value) for value in channel.in_weights[:, column]]
        curve["OutWeights"] = [float(value) for value in channel.out_weights[:, column]]
        curve["WeightedModes"] = [int(value) for value in channel.weighted_modes]
    else:
        keys = len(channel.times)
        curve["InWeights"] = [UNHELD_WEIGHT] * keys
        curve["OutWeights"] = [UNHELD_WEIGHT] * keys
        curve["WeightedModes"] = [UNHELD_WEIGHTED_MODE] * keys
    return curve


def _in_stage(channel, matrix, vector_sign):
    """``channel`` (a transform curve of the source's space) in the stage's, as the joints' curves are: the basis is a signed
    permutation, so each stage axis is one source axis times a sign, and a cubic Hermite curve, linear in its values and tangents,
    crosses it exactly by moving and scaling its columns. A position takes the sign, a quaternion's vector part the sign times the
    sign a quaternion's vector part takes crossing the basis, an Euler angle the sign times the basis' determinant (a turn about an
    axis crosses a reflection as the opposite turn), a scale none; a weight is a time ratio and only moves."""
    sources = np.argmax(np.abs(matrix), axis=1)
    signs = matrix[np.arange(3), sources]
    if not np.allclose(np.abs(signs), 1.0) or sorted(sources) != [0, 1, 2]:
        raise ValueError("the basis is not a signed permutation, a transform curve cannot cross it unsampled")
    if channel.kind == "pos":
        factors = signs
    elif channel.kind == "rot":
        factors = signs * vector_sign
    elif channel.kind == "euler":
        factors = signs * np.sign(np.linalg.det(matrix))
    else:
        factors = np.ones(3)
    order = list(sources) + list(range(3, channel.values.shape[1]))
    scale = np.concatenate([factors, np.ones(channel.values.shape[1] - 3)])
    moved = types.SimpleNamespace(**{name: getattr(channel, name) for name in channel.__slots__})
    moved.values = channel.values[:, order] * scale
    moved.in_slopes = channel.in_slopes[:, order] * scale
    moved.out_slopes = channel.out_slopes[:, order] * scale
    if channel.in_weights is not None:
        moved.in_weights = channel.in_weights[:, order]
        moved.out_weights = channel.out_weights[:, order]
    return moved


def _transform_curves(channels):
    """The transform curves ``channels`` (each a vector across its axes) as one scalar curve per axis, driving the member of the
    engine component the channel states for that axis, at the path the clip states, in the stage's space (as the joints' curves) and
    the source's units. Returns ``(the curves, how many channels state no component)``."""
    matrix, vector_sign = _reflection()
    curves = []
    unmapped = 0
    for channel in channels:
        if not len(channel.times):
            continue
        if not channel.component:
            unmapped += 1
            continue
        staged = _in_stage(channel, matrix, vector_sign)
        for column, member in enumerate(channel.members):
            curves.append(_scalar_curve(staged, column, {"Component": channel.component, "Path": channel.path, "Member": member}))
    return curves, unmapped


def _write_property_curves(stage, animation, clip, loose=(), homes=()):
    """The curves of ``clip`` that drive a property of a component or an object, as the child ``PropertyCurves`` of the clip's
    prim: the float curves, and the ``loose`` transform curves (the ones no joint takes). For each, the engine component it
    drives and the member of it, as the hook states them, the path of the object it sits on, the curve's pre and post wrap mode,
    and the keys exactly as the source holds them -- times, values and both tangents of a cubic Hermite curve, unsampled, and each
    key's in weight, out weight and weighted mode. A blend shape weight is the layer's own, and a humanoid muscle is solved into
    bone curves, so neither is one; a curve that states no engine component has no counterpart in the engine and is counted, not
    written. A float curve of an empty path is stated once for each of the ``homes`` (the paths in the rig of the objects of the
    Animators that play the clip, an empty one for an Animator on the rig's root), as the curve of that object. Returns ``(how many
    curves there are, how many of them are axes of a transform, how many curves have no counterpart in the engine)``."""
    curves = []
    unmapped = 0
    for channel in clip.of_kind("float"):
        if channel.attribute.startswith(BLEND_SHAPE_PREFIX) or channel.class_id == ANIMATOR_CLASS_ID or not len(channel.times):
            continue
        if not channel.component:
            unmapped += 1
            continue
        for path in (homes if homes and not channel.path else [channel.path]):
            curves.append(_scalar_curve(channel, 0, {"Component": channel.component, "Path": path, "Member": channel.members[0]}))
    transforms, transforms_unmapped = _transform_curves(loose)
    curves.extend(transforms)
    if curves:
        records.attach(stage, animation.GetPrim(), PROPERTY_CURVES, {"Curves": curves}, {"prims": 0, "attributes": 0})
    return len(curves), len(transforms), unmapped + transforms_unmapped


def write_events(stage, prim, events):
    """The animation ``events`` of a clip (``Clip.events``) as the child ``events`` of the clip's ``prim``: a list ``events`` of
    the objects the source states, in its order. Returns how many there are."""
    if not events:
        return 0
    records.attach(stage, prim, EVENTS, {"Events": list(events)}, {"prims": 0, "attributes": 0})
    return len(events)


def author_carrier(layer_path, name, clip):
    """Write ``clip`` once, on no rig, for a clip that no rig could place anything of: what it says without a skeleton --
    its identity, loop flag, length, blend shape curves with the renderer paths it authored them against, and its curves as the
    property curves they are (a transform curve as one scalar curve per axis) -- and, as ``Ruri:Unplaced``, how many curves it has
    that this layer cannot carry (``kind=count``). A clip with no curves at all is a pose of nothing and still has an identity a
    controller refers to."""
    rate, duration, times = _sampling(clip)
    frames = len(times)
    unplaced = {}
    loose = [channel for kind in ("pos", "rot", "euler", "scale") for channel in clip.of_kind(kind)]
    shapes = {}
    for channel in clip.of_kind("float"):
        if channel.attribute.startswith(BLEND_SHAPE_PREFIX):
            shapes[(channel.path, channel.attribute[len(BLEND_SHAPE_PREFIX):])] = (
                channel.sample(times)[:, 0] / BLEND_SHAPE_UNIT)
        elif channel.class_id == ANIMATOR_CLASS_ID:
            unplaced["float:{0}".format(channel.class_id)] = unplaced.get("float:{0}".format(channel.class_id), 0) + 1
    stage, animation = _define(layer_path, "Clip {0} on no rig".format(name), name, clip, rate, frames, duration)
    prim = animation.GetPrim()
    animation.CreateJointsAttr(Vt.TokenArray([]))
    _write_shapes(animation, shapes, frames)
    properties, transforms, unmapped = _write_property_curves(stage, animation, clip, loose)
    if unmapped:
        unplaced["property:engine"] = unmapped
    events = write_events(stage, prim, clip.events)
    if unplaced:
        prim.CreateAttribute("Ruri:Unplaced", Sdf.ValueTypeNames.StringArray, custom=True).Set(
            Vt.StringArray(["{0}={1}".format(reason, unplaced[reason]) for reason in sorted(unplaced)]))
    stage.GetRootLayer().Save()
    return {"written": True, "unplaced": unplaced, "joints": 0, "frames": frames, "blend_shapes": len(shapes), "rate": rate,
            "property_curves": properties, "transform_curves": transforms, "events": events}
