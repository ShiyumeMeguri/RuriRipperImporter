"""What the source says about a node, as ``Ruri:`` attributes on the prim that stands for it.

The attributes are of basic types only (string, int, bool, float, float[]), so a reader needs no
schema of ours to read them, and a prim keeps the name its source gave it in ``Ruri:SourcePath``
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
    _attribute(prim, "Ruri:SourcePath", Sdf.ValueTypeNames.String, source_path)
    _attribute(prim, "Ruri:Layer", Sdf.ValueTypeNames.Int, int(node.layer))
    _attribute(prim, "Ruri:ActiveSelf", Sdf.ValueTypeNames.Bool, bool(node.active_self))
    _attribute(prim, "Ruri:NodeKind", Sdf.ValueTypeNames.Token, node.kind)
    if node.tag and node.tag != UNTAGGED:
        _attribute(prim, "Ruri:Tag", Sdf.ValueTypeNames.String, node.tag)
    if not node.active_self:
        UsdGeom.Imageable(prim).CreateVisibilityAttr().Set(UsdGeom.Tokens.invisible)
    if node.kind in (kernel_statement.MESH, kernel_statement.SKINNED):
        _attribute(prim, "Ruri:CastShadows", Sdf.ValueTypeNames.Int, int(node.shadows))
    if node.camera is not None:
        camera(prim, node)
    if node.light is not None:
        light(prim, node)


def renderer_state(prim, node):
    """Whether the renderer ``prim`` stands for is itself enabled, apart from the activity of the object it sits on."""
    _attribute(prim, "Ruri:Enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))


def camera(prim, node):
    """The state of the camera ``node`` carries, as ``Ruri:Camera:`` attributes of ``prim``."""
    state = node.camera
    _attribute(prim, "Ruri:Camera:Enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))
    _attribute(prim, "Ruri:Camera:FieldOfView", Sdf.ValueTypeNames.Float, float(state["fov"]))
    _attribute(prim, "Ruri:Camera:Near", Sdf.ValueTypeNames.Float, float(state["near"]))
    _attribute(prim, "Ruri:Camera:Far", Sdf.ValueTypeNames.Float, float(state["far"]))
    _attribute(prim, "Ruri:Camera:Orthographic", Sdf.ValueTypeNames.Bool, bool(state["orthographic"]))
    _attribute(prim, "Ruri:Camera:OrthographicSize", Sdf.ValueTypeNames.Float, float(state["ortho_size"]))
    _attribute(prim, "Ruri:Camera:CullingMask", Sdf.ValueTypeNames.Int, int(state["culling_mask"]))
    _attribute(prim, "Ruri:Camera:Depth", Sdf.ValueTypeNames.Float, float(state["depth"]))
    _attribute(prim, "Ruri:Camera:TargetTexture", Sdf.ValueTypeNames.String, str(state["target_texture"]))


def light(prim, node):
    """The state of the light ``node`` carries, as ``Ruri:Light:`` attributes of ``prim``."""
    state = node.light
    _attribute(prim, "Ruri:Light:Enabled", Sdf.ValueTypeNames.Bool, bool(node.component_enabled))
    _attribute(prim, "Ruri:Light:Type", Sdf.ValueTypeNames.Int, int(state["kind"]))
    _attribute(prim, "Ruri:Light:Color", Sdf.ValueTypeNames.FloatArray,
               Vt.FloatArray([float(component) for component in state["color"]]))
    for key in ("intensity", "range", "reach", "angle", "inner_angle", "width", "height", "volume", "specular"):
        _attribute(prim, "Ruri:Light:" + _pascal(key), Sdf.ValueTypeNames.Float, float(state[key]))
    _attribute(prim, "Ruri:Light:Shadows", Sdf.ValueTypeNames.Bool, bool(state["shadows"]))
    _attribute(prim, "Ruri:Light:ShadowResolution", Sdf.ValueTypeNames.Int, int(state["shadow_resolution"]))


def _pascal(key):
    return "".join(word.capitalize() for word in key.split("_"))
