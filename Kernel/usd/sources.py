"""What the source says about a node, as ``Ruri:`` attributes on the prim that stands for it.

The attributes are of basic types only (string, int, bool, float, float[]), so a reader needs no
schema of ours to read them, and a prim keeps the name its source gave it in ``Ruri:sourcePath``
whatever USD allowed it to be called.
"""

from __future__ import annotations

from pxr import Sdf, UsdGeom, Vt

from .. import statement as kernel_statement


UNTAGGED = "Untagged"


def _attribute(prim, name, kind, value):
    prim.CreateAttribute(name, kind, custom=True).Set(value)


def describe(prim, node, source_path):
    """The node's place in its source, whether its own object is active (activeSelf, whatever its ancestors are), what it is, and its tag unless that is the default."""
    _attribute(prim, "Ruri:sourcePath", Sdf.ValueTypeNames.String, source_path)
    _attribute(prim, "Ruri:layer", Sdf.ValueTypeNames.Int, int(node.layer))
    _attribute(prim, "Ruri:activeSelf", Sdf.ValueTypeNames.Bool, bool(node.active_self))
    _attribute(prim, "Ruri:nodeKind", Sdf.ValueTypeNames.Token, node.kind)
    if node.tag and node.tag != UNTAGGED:
        _attribute(prim, "Ruri:tag", Sdf.ValueTypeNames.String, node.tag)
    if not node.active_self:
        UsdGeom.Imageable(prim).CreateVisibilityAttr().Set(UsdGeom.Tokens.invisible)
    if node.kind in (kernel_statement.MESH, kernel_statement.SKINNED):
        _attribute(prim, "Ruri:castShadows", Sdf.ValueTypeNames.Int, int(node.shadows))
    if node.camera is not None:
        camera(prim, node)
    if node.light is not None:
        light(prim, node)


def renderer_state(prim, node):
    """Whether the renderer ``prim`` stands for is itself enabled, apart from the activity of the object it sits on."""
    _attribute(prim, "Ruri:enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))


def camera(prim, node):
    """The state of the camera ``node`` carries, as ``Ruri:Camera:`` attributes of ``prim``."""
    state = node.camera
    _attribute(prim, "Ruri:Camera:enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))
    _attribute(prim, "Ruri:Camera:fieldOfView", Sdf.ValueTypeNames.Float, float(state["fov"]))
    _attribute(prim, "Ruri:Camera:near", Sdf.ValueTypeNames.Float, float(state["near"]))
    _attribute(prim, "Ruri:Camera:far", Sdf.ValueTypeNames.Float, float(state["far"]))
    _attribute(prim, "Ruri:Camera:orthographic", Sdf.ValueTypeNames.Bool, bool(state["orthographic"]))
    _attribute(prim, "Ruri:Camera:orthographicSize", Sdf.ValueTypeNames.Float, float(state["ortho_size"]))
    _attribute(prim, "Ruri:Camera:cullingMask", Sdf.ValueTypeNames.Int, int(state["culling_mask"]))
    _attribute(prim, "Ruri:Camera:depth", Sdf.ValueTypeNames.Float, float(state["depth"]))
    _attribute(prim, "Ruri:Camera:targetTexture", Sdf.ValueTypeNames.String, str(state["target_texture"]))


def light(prim, node):
    """The state of the light ``node`` carries, as ``Ruri:Light:`` attributes of ``prim``."""
    state = node.light
    _attribute(prim, "Ruri:Light:enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))
    _attribute(prim, "Ruri:Light:type", Sdf.ValueTypeNames.Int, int(state["kind"]))
    _attribute(prim, "Ruri:Light:color", Sdf.ValueTypeNames.FloatArray,
               Vt.FloatArray([float(component) for component in state["color"]]))
    for key in ("intensity", "range", "reach", "angle", "inner_angle", "width", "height", "volume", "specular"):
        _attribute(prim, "Ruri:Light:" + _camel(key), Sdf.ValueTypeNames.Float, float(state[key]))
    _attribute(prim, "Ruri:Light:shadows", Sdf.ValueTypeNames.Bool, bool(state["shadows"]))
    _attribute(prim, "Ruri:Light:shadowResolution", Sdf.ValueTypeNames.Int, int(state["shadow_resolution"]))


def _camel(key):
    head, *tail = key.split("_")
    return head + "".join(word.capitalize() for word in tail)
