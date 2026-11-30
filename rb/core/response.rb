# Notion SDK response

require_relative '../utility/struct/voxgig_struct'

class NotionResponse
  attr_accessor :status, :status_text, :headers, :json_func, :body, :err, :unreadable

  def initialize(resmap = {})
    resmap ||= {}
    s = NotionStruct.getprop(resmap, "status")
    @status = s.is_a?(Numeric) ? s.to_i : -1
    st = NotionStruct.getprop(resmap, "statusText")
    @status_text = st.is_a?(String) ? st : ""
    @headers = NotionStruct.getprop(resmap, "headers")
    jf = NotionStruct.getprop(resmap, "json")
    @json_func = jf.is_a?(Proc) ? jf : nil
    @body = NotionStruct.getprop(resmap, "body")
    @err = NotionStruct.getprop(resmap, "err")
    # Set by a transport that could not read a non-blank body as JSON.
    @unreadable = true == NotionStruct.getprop(resmap, "unreadable")
  end
end
