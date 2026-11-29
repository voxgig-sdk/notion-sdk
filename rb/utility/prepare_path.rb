# Notion SDK utility: prepare_path
require_relative 'struct/voxgig_struct'
module NotionUtilities
  PreparePath = ->(ctx) {
    point = ctx.point
    parts = []
    if point
      p = NotionStruct.getprop(point, "parts")
      parts = p if p.is_a?(Array)
    end
    NotionStruct.join(parts, "/", true)
  }
end
