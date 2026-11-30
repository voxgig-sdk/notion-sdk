# Notion SDK result

require_relative '../utility/struct/voxgig_struct'

class NotionResult
  attr_accessor :ok, :status, :status_text, :headers, :body, :text, :err, :resdata, :resmatch,
                :paging, :streaming, :stream

  def initialize(resmap = {})
    resmap ||= {}
    @ok = NotionStruct.getprop(resmap, "ok") == true
    s = NotionStruct.getprop(resmap, "status")
    @status = s.is_a?(Numeric) ? s.to_i : -1
    st = NotionStruct.getprop(resmap, "statusText")
    @status_text = st.is_a?(String) ? st : ""
    h = NotionStruct.getprop(resmap, "headers")
    @headers = h.is_a?(Hash) ? h : {}
    @body = NotionStruct.getprop(resmap, "body")
    # The body verbatim, where the transport read it as text.
    @text = NotionStruct.getprop(resmap, "text")
    @err = NotionStruct.getprop(resmap, "err")
    @resdata = NotionStruct.getprop(resmap, "resdata")
    rm = NotionStruct.getprop(resmap, "resmatch")
    @resmatch = rm.is_a?(Hash) ? rm : nil
  end
end
