# Page entity test

require "minitest/autorun"
require "json"
require_relative "../Notion_sdk"
require_relative "runner"

class Notion::PageEntityTest < Minitest::Test
  # main.kit.test.live.strict is true (the default is true): a live
  # request that fails, or a live test missing an input it needs,
  # fails the test.
  # An account with no record for a test to read skips it either way.
  LIVE_STRICT = true

  def test_create_instance
    testsdk = NotionSDK.test(nil, nil)
    ent = testsdk.Page(nil)
    assert !ent.nil?
  end

  def test_validate
    cfg = NotionConfig.shared_config
    unless cfg["feature"].is_a?(Hash) && cfg["feature"].key?("validate")
      skip("feature not present in this SDK: validate")
    end
    client = NotionSDK.test(nil, { "feature" => { "validate" => { "active" => true } } })
    err = assert_raises(StandardError) do
      client.Page(nil).load({ "id" => 1 }, nil)
    end
    assert_equal "validate_failed", err.code
  end

  def test_basic_flow
    setup = page_basic_setup(nil)
    # Per-op sdk-test-control.json skip.
    _live = setup[:live] || false
    ["create", "update", "load"].each do |_op|
      _should_skip, _reason = Runner.is_control_skipped("entityOp", "page." + _op, _live ? "live" : "unit")
      if _should_skip
        skip(_reason || "skipped via sdk-test-control.json")
        return
      end
    end
    if setup[:live] && ENV["VOXGIG_GETONLY_GUARD"] == "TRUE"
      puts "LIVE STEP {\"id\":\"page.create.0\",\"state\":\"excluded\",\"attempted\":false,\"reason\":\"GET-only live run: needs POST /pages\"}"
      puts "LIVE STEP {\"id\":\"page.update.1\",\"state\":\"excluded\",\"attempted\":false,\"reason\":\"GET-only live run: needs PATCH /pages/{id}\"}"
      puts "LIVE STEP {\"id\":\"page.load.2\",\"state\":\"excluded\",\"attempted\":false,\"reason\":\"GET-only live run: reads a record only page.create.0 gives\"}"
      skip("Live coverage incomplete: page.create.0 excluded (GET-only live run: needs POST /pages); page.update.1 excluded (GET-only live run: needs PATCH /pages/{id}); page.load.2 excluded (GET-only live run: reads a record only page.create.0 gives)")
    end

    client = setup[:client]

    Runner.live_pace if setup[:live]
    # CREATE
    page_ref01_ent = client.Page(nil)
    page_ref01_data = Helpers.to_map(Vs.getprop(
      Vs.getpath(setup[:data], "new.page"), "page_ref01"))

    page_ref01_data_result = page_ref01_ent.create(page_ref01_data, nil)
    page_ref01_data = Helpers.to_map(page_ref01_data_result.respond_to?(:data_get) ? page_ref01_data_result.data_get : page_ref01_data_result)
    assert !page_ref01_data.nil?
    assert !page_ref01_data["id"].nil?

    Runner.live_pace if setup[:live]
    # UPDATE
    page_ref01_data_up0_up = {
      "id" => page_ref01_data["id"],
    }

    page_ref01_markdef_up0_name = "created_time"
    page_ref01_markdef_up0_value = "Mark01-page_ref01_#{setup[:now]}"
    page_ref01_data_up0_up[page_ref01_markdef_up0_name] = page_ref01_markdef_up0_value

    page_ref01_resdata_up0_result = page_ref01_ent.update(page_ref01_data_up0_up, nil)
    page_ref01_resdata_up0 = Helpers.to_map(page_ref01_resdata_up0_result.respond_to?(:data_get) ? page_ref01_resdata_up0_result.data_get : page_ref01_resdata_up0_result)
    assert !page_ref01_resdata_up0.nil?
    assert Runner.live_same_id(page_ref01_resdata_up0["id"], page_ref01_data_up0_up["id"])
    assert_equal page_ref01_resdata_up0[page_ref01_markdef_up0_name], page_ref01_markdef_up0_value

    Runner.live_pace if setup[:live]
    # LOAD
    page_ref01_match_dt0 = {
      "id" => page_ref01_data["id"],
    }
    page_ref01_data_dt0_loaded = page_ref01_ent.load(page_ref01_match_dt0, nil)
    page_ref01_data_dt0_load_result = Helpers.to_map(page_ref01_data_dt0_loaded.respond_to?(:data_get) ? page_ref01_data_dt0_loaded.data_get : page_ref01_data_dt0_loaded)
    assert !page_ref01_data_dt0_load_result.nil?
    assert Runner.live_same_id(page_ref01_data_dt0_load_result["id"], page_ref01_data["id"])

  end
end

def page_basic_setup(extra)
  Runner.load_env_local

  entity_data_file = File.join(__dir__, "..", "..", ".sdk", "test", "entity", "page", "PageTestData.json")
  entity_data_source = File.read(entity_data_file, encoding: "UTF-8")
  entity_data = JSON.parse(entity_data_source)

  options = {}
  options["entity"] = entity_data["existing"]

  client = NotionSDK.test(options, extra)

  # Generate idmap via transform.
  idmap = Vs.transform(
    ["page01", "page02", "page03"],
    {
      "`$PACK`" => ["", {
        "`$KEY`" => "`$COPY`",
        "`$VAL`" => ["`$FORMAT`", "upper", "`$COPY`"],
      }],
    }
  )

  # Whether *_ENTID supplied the idmap, read before env_override consumes
  # it: without it, the ids a live flow binds are the fixture's synthetic ones.
  entid_env_raw = ENV["NOTION_TEST_PAGE_ENTID"]
  idmap_overridden = !entid_env_raw.nil? && entid_env_raw.strip.start_with?("{")

  env = Runner.env_override({
    "NOTION_TEST_PAGE_ENTID" => idmap,
    "NOTION_TEST_LIVE" => "FALSE",
    "NOTION_TEST_EXPLAIN" => "FALSE",
    "NOTION_APIKEY" => "",
  })

  idmap_resolved = Helpers.to_map(
    env["NOTION_TEST_PAGE_ENTID"])
  if idmap_resolved.nil?
    idmap_resolved = Helpers.to_map(idmap)
  end

  if env["NOTION_TEST_LIVE"] == "TRUE"
    merged_opts = Vs.merge([
      # FIRST, so the generated fields below win: sdk-test-control.json's
      # test.client.options adds to the live client, it does not redirect it.
      Runner.live_client_options,
      {
        "apikey" => env["NOTION_APIKEY"],
      },
      extra || {},
    ])
    client = NotionSDK.new(Helpers.to_map(merged_opts))
  end

  live = env["NOTION_TEST_LIVE"] == "TRUE"
  {
    client: client,
    data: entity_data,
    idmap: idmap_resolved,
    env: env,
    explain: env["NOTION_TEST_EXPLAIN"] == "TRUE",
    live: live,
    synthetic_only: live && !idmap_overridden,
    now: (Time.now.to_f * 1000).to_i,
  }
end
