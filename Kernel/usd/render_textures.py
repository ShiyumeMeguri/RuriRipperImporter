"""A render texture asset as one record layer.

The statement hands a render texture over as the descriptor the source serializes. The layer is a record of those facts
(``records``: ``Ruri:`` attributes of basic types on one prim); a camera or an image that targets the texture states the
texture's key, and the reader of the layer builds the texture from the descriptor.
"""

from __future__ import annotations

from . import records


def record_of(texture):
    """What the layer of ``texture`` (``statement.RenderTexture``) states, as the record ``records`` writes."""
    return {
        "SourceKey": texture.key,
        "SourceName": texture.name,
        "Width": texture.width,
        "Height": texture.height,
        "VolumeDepth": texture.volume_depth,
        "Dimension": texture.dimension,
        "AntiAliasing": texture.anti_aliasing,
        "MipCount": texture.mip_count,
        "ColorFormat": texture.color_format,
        "DepthStencilFormat": texture.depth_stencil_format,
        "ShadowSamplingMode": texture.shadow_sampling_mode,
        "MipMap": texture.mip_map,
        "GenerateMips": texture.generate_mips,
        "Srgb": texture.srgb,
        "UseDynamicScale": texture.dynamic_scale,
        "BindMultisampled": texture.bind_ms,
        "FilterMode": texture.filter_mode,
        "Aniso": texture.aniso,
        "MipBias": texture.mip_bias,
        "WrapU": texture.wrap_u,
        "WrapV": texture.wrap_v,
        "WrapW": texture.wrap_w,
    }


def author(layer_path, texture):
    """Write ``texture`` (``statement.RenderTexture``) as the layer at ``layer_path``. Returns the counts of what the layer holds."""
    return records.author(layer_path, record_of(texture), "Render texture {0}".format(texture.name))
