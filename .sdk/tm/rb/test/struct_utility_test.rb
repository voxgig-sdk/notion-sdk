# Notion SDK struct utility test
#
# Corpus sections run through the vendored omni runner, via the resolver
# in test/omni.rb (struct-runner shape over native voxgig_omni;
# test/struct_runner.rb is retired - see
# docs/design/vendor-tag-rollout.md).

require 'minitest/autorun'
require 'json'
require_relative '../Notion_sdk'
require_relative 'omni'

# A helper for deep equality comparison using JSON round-trip.
def deep_equal(a, b)
  normalize = lambda { |v|
    case v
    when Hash
      sorted = {}
      v.keys.sort.each { |k| sorted[k] = normalize.call(v[k]) }
      sorted
    when Array
      v.map { |e| normalize.call(e) }
    else
      v
    end
  }
  JSON.generate(normalize.call(a)) == JSON.generate(normalize.call(b))
rescue
  a == b
end

# Path to the JSON test file
STRUCT_TEST_JSON_FILE = File.join(__dir__, '../SDKREL/.sdk/test/test.json')

class StructUtilityTest < Minitest::Test
  def setup
    # The struct corpus drives the LIVE SDK's struct utilities, as ts does.
    @client       = NotionSDK.test(nil, nil)
    @runner       = NotionOmni.make_runner(STRUCT_TEST_JSON_FILE, @client)
    @runpack      = @runner.call('struct')
    @spec         = @runpack[:spec]
    @runset       = @runpack[:runset]
    @runsetflags  = @runpack[:runsetflags]
    @struct       = NotionStruct
    @minor_spec   = @spec["minor"]
    @walk_spec    = @spec["walk"]
    @merge_spec   = @spec["merge"]
    @getpath_spec = @spec["getpath"]
    @inject_spec  = @spec["inject"]
  end

  def test_exists
    %i[
      clone delprop escre escurl filter flatten getdef getelem getpath getprop
      haskey inject isempty isfunc iskey islist ismap isnode items join jsonify
      keysof merge pad pathify select setpath setprop size slice strkey stringify
      transform typify typename validate walk jm jt
      checkPlacement injectorArgs injectChild
    ].each do |meth|
      assert_respond_to @struct, meth, "Expected NotionStruct to respond to #{meth}"
    end
  end

  # --- Minor tests ---

  def test_minor_isnode
    @runsetflags.call(@minor_spec["isnode"], {}, NotionStruct.method(:isnode))
  end

  def test_minor_ismap
    @runsetflags.call(@minor_spec["ismap"], {}, NotionStruct.method(:ismap))
  end

  def test_minor_islist
    @runsetflags.call(@minor_spec["islist"], {}, NotionStruct.method(:islist))
  end

  def test_minor_iskey
    @runsetflags.call(@minor_spec["iskey"], { "null" => false }, NotionStruct.method(:iskey))
  end

  def test_minor_strkey
    @runsetflags.call(@minor_spec["strkey"], { "null" => false }, NotionStruct.method(:strkey))
  end

  def test_minor_isempty
    @runsetflags.call(@minor_spec["isempty"], { "null" => false }, NotionStruct.method(:isempty))
  end

  def test_minor_isfunc
    @runsetflags.call(@minor_spec["isfunc"], {}, NotionStruct.method(:isfunc))
    f0 = -> { nil }
    assert_equal true, NotionStruct.isfunc(f0)
    assert_equal false, NotionStruct.isfunc(123)
  end

  def test_minor_clone
    @runsetflags.call(@minor_spec["clone"], { "null" => false }, NotionStruct.method(:clone))
    f0 = -> { nil }
    result = NotionStruct.clone({ "a" => f0 })
    assert_equal true, deep_equal(result, { "a" => f0 })
  end

  def test_minor_escre
    @runsetflags.call(@minor_spec["escre"], {}, NotionStruct.method(:escre))
  end

  def test_minor_escurl
    @runsetflags.call(@minor_spec["escurl"], {}, NotionStruct.method(:escurl))
  end

  def test_minor_stringify
    @runsetflags.call(@minor_spec["stringify"], {}, lambda { |vin|
      value = vin.key?("val") ? (vin["val"] == NotionOmni::NULLMARK ? "null" : vin["val"]) : ""
      NotionStruct.stringify(value, vin["max"])
    })
  end

  def test_minor_pathify
    @runsetflags.call(@minor_spec["pathify"], { "null" => false }, lambda { |vin|
      path = vin.key?("path") ? vin["path"] : NotionStruct::UNDEF
      NotionStruct.pathify(path, vin["startin"] || vin["from"], vin["endin"])
    })
  end

  def test_minor_items
    @runsetflags.call(@minor_spec["items"], {}, NotionStruct.method(:items))
  end

  def test_minor_getprop
    @runsetflags.call(@minor_spec["getprop"], { "null" => false }, lambda { |vin|
      if vin["alt"].nil?
        NotionStruct.getprop(vin["val"], vin["key"])
      else
        NotionStruct.getprop(vin["val"], vin["key"], vin["alt"])
      end
    })
  end

  def test_minor_getelem
    @runsetflags.call(@minor_spec["getelem"], { "null" => false }, lambda { |vin|
      if vin.key?("alt")
        NotionStruct.getelem(vin["val"], vin["key"], vin["alt"])
      else
        NotionStruct.getelem(vin["val"], vin["key"])
      end
    })
  end

  def test_minor_edge_getprop
    strarr = ['a', 'b', 'c', 'd', 'e']
    assert deep_equal(NotionStruct.getprop(strarr, 2), 'c')
    assert deep_equal(NotionStruct.getprop(strarr, '2'), 'c')
    intarr = [2, 3, 5, 7, 11]
    assert deep_equal(NotionStruct.getprop(intarr, 2), 5)
    assert deep_equal(NotionStruct.getprop(intarr, '2'), 5)
  end

  def test_minor_setprop
    @runsetflags.call(@minor_spec["setprop"], { "null" => false }, lambda { |vin|
      if vin.key?("val")
        NotionStruct.setprop(vin["parent"], vin["key"], vin["val"])
      else
        NotionStruct.setprop(vin["parent"], vin["key"])
      end
    })
  end

  def test_minor_delprop
    @runsetflags.call(@minor_spec["delprop"], {}, lambda { |vin|
      NotionStruct.delprop(vin["parent"], vin["key"])
    })
  end

  def test_minor_edge_setprop
    strarr0 = ['a', 'b', 'c', 'd', 'e']
    strarr1 = ['a', 'b', 'c', 'd', 'e']
    assert deep_equal(NotionStruct.setprop(strarr0, 2, 'C'), ['a', 'b', 'C', 'd', 'e'])
    assert deep_equal(NotionStruct.setprop(strarr1, '2', 'CC'), ['a', 'b', 'CC', 'd', 'e'])
  end

  def test_minor_haskey
    @runsetflags.call(@minor_spec["haskey"], { "null" => false }, lambda { |vin|
      NotionStruct.haskey(vin["src"], vin["key"])
    })
  end

  def test_minor_keysof
    @runsetflags.call(@minor_spec["keysof"], {}, NotionStruct.method(:keysof))
  end

  def test_minor_join
    @runsetflags.call(@minor_spec["join"], { "null" => false }, lambda { |vin|
      NotionStruct.join(vin["val"], vin["sep"], vin["url"])
    })
  end

  def test_minor_jsonify
    @runsetflags.call(@minor_spec["jsonify"], { "null" => false }, lambda { |vin|
      NotionStruct.jsonify(vin["val"], vin["flags"])
    })
  end

  def test_minor_flatten
    @runsetflags.call(@minor_spec["flatten"], {}, lambda { |vin|
      NotionStruct.flatten(vin["val"], vin["depth"])
    })
  end

  def test_minor_filter
    checks = {
      "gt3" => lambda { |item| item[1].is_a?(Numeric) && item[1] > 3 },
      "lt3" => lambda { |item| item[1].is_a?(Numeric) && item[1] < 3 },
    }
    @runsetflags.call(@minor_spec["filter"], {}, lambda { |vin|
      check = checks[vin["check"]] || lambda { |_item| true }
      NotionStruct.filter(vin["val"], check)
    })
  end

  def test_minor_typename
    @runsetflags.call(@minor_spec["typename"], {}, NotionStruct.method(:typename))
  end

  def test_minor_typify
    @runsetflags.call(@minor_spec["typify"], { "null" => false }, NotionStruct.method(:typify))
  end

  def test_minor_size
    @runsetflags.call(@minor_spec["size"], { "null" => false }, NotionStruct.method(:size))
  end

  def test_minor_slice
    @runsetflags.call(@minor_spec["slice"], { "null" => false }, lambda { |vin|
      NotionStruct.slice(vin["val"], vin["start"], vin["end"])
    })
  end

  def test_minor_pad
    @runsetflags.call(@minor_spec["pad"], {}, lambda { |vin|
      NotionStruct.pad(vin["val"], vin["pad"], vin["char"])
    })
  end

  def test_minor_setpath
    @runsetflags.call(@minor_spec["setpath"], {}, lambda { |vin|
      NotionStruct.setpath(vin["store"], vin["path"], vin["val"])
    })
  end

  def test_minor_getdef
    f0 = -> { nil }
    assert_equal 1, NotionStruct.getdef(1, 2)
    assert_equal 2, NotionStruct.getdef(nil, 2)
    assert_equal "a", NotionStruct.getdef("a", "b")
    assert_equal "b", NotionStruct.getdef(nil, "b")
  end

  # --- Walk tests ---

  def test_walk_log
    spec_log = @walk_spec["log"]
    test_input = NotionStruct.clone(spec_log["in"])
    expected_log = spec_log["out"]

    log = []

    walklog = lambda do |key, val, parent, path|
      k_str = key.nil? ? "" : NotionStruct.stringify(key)
      p_str = parent.nil? ? "" : NotionStruct.stringify(parent)
      v_str = NotionStruct.stringify(val)
      t_str = NotionStruct.pathify(path)
      log << "k=#{k_str}, v=#{v_str}, p=#{p_str}, t=#{t_str}"
      val
    end

    # after only
    NotionStruct.walk(test_input, nil, walklog)
    assert deep_equal(log, expected_log["after"]),
      "Walk log (after) failed.\nExpected: #{expected_log["after"].inspect}\nGot: #{log.inspect}"

    log = []
    test_input = NotionStruct.clone(spec_log["in"])
    # before only
    NotionStruct.walk(test_input, walklog)
    assert deep_equal(log, expected_log["before"]),
      "Walk log (before) failed.\nExpected: #{expected_log["before"].inspect}\nGot: #{log.inspect}"

    log = []
    test_input = NotionStruct.clone(spec_log["in"])
    # both
    NotionStruct.walk(test_input, walklog, walklog)
    assert deep_equal(log, expected_log["both"]),
      "Walk log (both) failed.\nExpected: #{expected_log["both"].inspect}\nGot: #{log.inspect}"
  end

  def test_walk_basic
    spec_basic = @walk_spec["basic"]
    spec_basic["set"].each do |tc|
      input = tc["in"]
      expected = tc["out"]

      walkpath = lambda do |_key, val, _parent, path|
        val.is_a?(String) ? "#{val}~#{path.join('.')}" : val
      end

      result = NotionStruct.walk(input, walkpath)
      assert deep_equal(result, expected), "Walk basic: expected #{expected.inspect}, got #{result.inspect}"
    end
  end

  def test_walk_depth
    @runsetflags.call(@walk_spec["depth"], { "null" => false }, lambda { |vin|
      top = nil
      cur = nil
      copy = lambda { |key, val, _parent, _path|
        if key.nil? || NotionStruct.isnode(val)
          child = NotionStruct.islist(val) ? [] : {}
          if key.nil?
            top = cur = child
          else
            cur[key.is_a?(String) ? key : key.to_s] = child
            cur = child
          end
        else
          cur[key.is_a?(String) ? key : key.to_s] = val
        end
        val
      }
      NotionStruct.walk(vin["src"], copy, nil, vin["maxdepth"])
      top
    })
  end

  def test_walk_copy
    cur = []
    walkcopy = lambda { |key, val, _parent, path|
      if key.nil?
        cur = []
        cur[0] = NotionStruct.ismap(val) ? {} : NotionStruct.islist(val) ? [] : val
        next val
      end
      v = val
      i = NotionStruct.size(path)
      if NotionStruct.isnode(v)
        v = NotionStruct.ismap(v) ? {} : []
        cur[i] = v
      end
      NotionStruct.setprop(cur[i - 1], key, v)
      val
    }
    @runsetflags.call(@walk_spec["copy"], {}, lambda { |vin|
      NotionStruct.walk(vin, walkcopy)
      cur[0]
    })
  end

  # --- Merge tests ---

  def test_merge_basic
    spec_merge = @merge_spec["basic"]
    test_input = NotionStruct.clone(spec_merge["in"])
    expected_output = spec_merge["out"]
    result = NotionStruct.merge(test_input)
    assert deep_equal(result, expected_output),
      "Merge basic: expected #{expected_output.inspect}, got #{result.inspect}"
  end

  def test_merge_cases
    @runsetflags.call(@merge_spec["cases"], {}, NotionStruct.method(:merge))
  end

  def test_merge_array
    @runsetflags.call(@merge_spec["array"], {}, NotionStruct.method(:merge))
  end

  def test_merge_integrity
    @runsetflags.call(@merge_spec["integrity"], {}, NotionStruct.method(:merge))
  end

  def test_merge_depth
    @runsetflags.call(@merge_spec["depth"], {}, lambda { |vin|
      NotionStruct.merge(vin["val"], vin["depth"])
    })
  end

  def test_merge_special
    f0 = -> { nil }
    assert deep_equal(NotionStruct.merge([f0]), f0)
    assert deep_equal(NotionStruct.merge([nil, f0]), f0)
    assert deep_equal(NotionStruct.merge([{ "a" => f0 }]), { "a" => f0 })
    assert deep_equal(NotionStruct.merge([{ "a" => { "b" => f0 } }]), { "a" => { "b" => f0 } })
  end

  # --- getpath tests ---

  def test_getpath_basic
    @runsetflags.call(@getpath_spec["basic"], { "null" => false }, lambda { |vin|
      NotionStruct.getpath(vin["store"], vin["path"])
    })
  end

  def test_getpath_relative
    @runsetflags.call(@getpath_spec["relative"], { "null" => false }, lambda { |vin|
      injdef = {}
      injdef['dparent'] = vin["dparent"] if vin.key?("dparent")
      injdef['dpath'] = vin["dpath"].split('.') if vin.key?("dpath") && vin["dpath"].is_a?(String)
      injdef['dpath'] = vin["dpath"] if vin.key?("dpath") && vin["dpath"].is_a?(Array)
      NotionStruct.getpath(vin["store"], vin["path"], injdef)
    })
  end

  def test_getpath_handler
    @runsetflags.call(@getpath_spec["handler"], { "null" => false }, lambda { |vin|
      store = {
        '$TOP' => vin["store"],
        '$FOO' => lambda { 'foo' }
      }
      injdef = {
        'handler' => lambda { |inj, val, ref, _store|
          val.respond_to?(:call) ? val.call : val
        }
      }
      NotionStruct.getpath(store, vin["path"], injdef)
    })
  end

  def test_getpath_special
    @runsetflags.call(@getpath_spec["special"], { "null" => false }, lambda { |vin|
      injdef = vin.key?("inj") ? vin["inj"] : nil
      NotionStruct.getpath(vin["store"], vin["path"], injdef)
    })
  end

  # --- inject tests ---

  def test_inject_basic
    basic_spec = @inject_spec["basic"]
    test_input = NotionStruct.clone(basic_spec["in"])
    result = NotionStruct.inject(test_input["val"], test_input["store"])
    expected = basic_spec["out"]
    assert deep_equal(result, expected),
      "Inject basic: expected #{expected.inspect}, got #{result.inspect}"
  end

  def test_inject_string
    testcases = @inject_spec["string"]["set"]
    testcases.each do |entry|
      vin = NotionStruct.clone(entry["in"])
      expected = entry["out"]
      result = NotionStruct.inject(vin["val"], vin["store"])
      assert deep_equal(result, expected),
        "Inject string: expected #{expected.inspect}, got #{result.inspect}"
    end
  end

  def test_inject_deep
    testcases = @inject_spec["deep"]["set"]
    testcases.each do |entry|
      vin = NotionStruct.clone(entry["in"])
      expected = entry["out"]
      result = NotionStruct.inject(vin["val"], vin["store"])
      assert deep_equal(result, expected),
        "Inject deep: expected #{expected.inspect}, got #{result.inspect}"
    end
  end

  # --- transform tests ---

  def test_transform_basic
    basic_spec = @spec["transform"]["basic"]
    test_input = NotionStruct.clone(basic_spec["in"])
    expected = basic_spec["out"]
    result = NotionStruct.transform(test_input["data"], test_input["spec"])
    assert deep_equal(result, expected),
      "Transform basic: expected #{expected.inspect}, got #{result.inspect}"
  end

  def test_transform_paths
    @runsetflags.call(@spec["transform"]["paths"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_cmds
    @runsetflags.call(@spec["transform"]["cmds"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_each
    @runsetflags.call(@spec["transform"]["each"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_pack
    @runsetflags.call(@spec["transform"]["pack"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_ref
    @runsetflags.call(@spec["transform"]["ref"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_format
    @runsetflags.call(@spec["transform"]["format"], { "null" => false }, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_apply
    @runsetflags.call(@spec["transform"]["apply"], {}, lambda { |vin|
      NotionStruct.transform(vin["data"], vin["spec"])
    })
  end

  def test_transform_edge_apply
    result = NotionStruct.transform({}, ['`$APPLY`', lambda { |v, _s, _i| 1 + v }, 1])
    assert_equal 2, result
  end

  def test_transform_modify
    @runsetflags.call(@spec["transform"]["modify"], {}, lambda { |vin|
      NotionStruct.transform(
        vin["data"],
        vin["spec"],
        {
          'modify' => lambda { |val, key, parent, *_rest|
            if !key.nil? && !parent.nil? && val.is_a?(String)
              parent[key.to_s] = '@' + val
            end
          }
        }
      )
    })
  end

  def test_transform_extra
    result = NotionStruct.transform(
      { "a" => 1 },
      { "x" => "`a`", "b" => "`$COPY`", "c" => "`$UPPER`" },
      {
        'extra' => {
          "b" => 2,
          "$UPPER" => lambda { |inj, *_args|
            path = inj.path
            NotionStruct.getprop(path, path.length - 1).to_s.upcase
          }
        }
      }
    )
    expected = { "x" => 1, "b" => 2, "c" => "C" }
    assert deep_equal(result, expected),
      "Transform extra: expected #{expected.inspect}, got #{result.inspect}"
  end

  def test_transform_funcval
    f0 = -> { 99 }
    assert deep_equal(NotionStruct.transform({}, { "x" => 1 }), { "x" => 1 })
    assert deep_equal(NotionStruct.transform({}, { "x" => f0 }), { "x" => f0 })
    assert deep_equal(NotionStruct.transform({ "a" => 1 }, { "x" => "`a`" }), { "x" => 1 })
    assert deep_equal(NotionStruct.transform({ "f0" => f0 }, { "x" => "`f0`" }), { "x" => f0 })
  end

  # --- validate tests ---

  # Each validate group, and its null flag. test_validate_every_group fails
  # on a group the corpus holds and this table leaves out.
  VALIDATE_GROUPS = {
    "basic" => false,
    "child" => true,
    "nof" => false,
    "exact" => true,
    "invalid" => false,
    "special" => true,
    "directive" => false,
    "all" => false,
    "len" => false,
    "range" => false,
    "rest" => false,
    "like" => false,
    "unknown" => false,
  }.freeze

  VALIDATE_GROUPS.each do |name, null_flag|
    define_method("test_validate_#{name}") do
      @runsetflags.call(@spec["validate"][name], null_flag ? {} : { "null" => false }, lambda { |vin|
        NotionStruct.validate(vin["data"], vin["spec"], vin["inj"])
      })
    end
  end

  def test_validate_every_group
    groups = @spec["validate"].select { |_name, group| group.is_a?(Hash) }.keys
    refute_empty groups, "the corpus holds no validate group"
    assert_equal [], groups - VALIDATE_GROUPS.keys,
      "the corpus holds validate groups this runner does not run"
  end

  def test_validate_edge
    errs = []
    NotionStruct.validate({ "x" => 1 }, { "x" => '`$INSTANCE`' }, { 'errs' => errs })
    assert_equal 'Expected field x to be instance, but found integer: 1.', errs[0]
  end

  def test_validate_custom
    errs = []
    extra = {
      "$INTEGER" => lambda { |inj, *_args|
        key = inj.key
        out = NotionStruct.getprop(inj.dparent, key)

        t = NotionStruct.typify(out)
        if 0 == (NotionStruct::T_integer & t)
          inj.errs.push("Not an integer at #{inj.path[1..-1].join('.')}: #{out}")
          return nil
        end
        out
      }
    }

    shape = { "a" => '`$INTEGER`' }

    out = NotionStruct.validate({ "a" => 1 }, shape, { 'extra' => extra, 'errs' => errs })
    assert deep_equal(out, { "a" => 1 })
    assert_equal 0, errs.length

    out = NotionStruct.validate({ "a" => "A" }, shape, { 'extra' => extra, 'errs' => errs })
    assert deep_equal(out, { "a" => "A" })
    assert deep_equal(errs, ["Not an integer at a: A"])
  end

  # --- select tests ---

  def test_select_basic
    @runsetflags.call(@spec["select"]["basic"], {}, lambda { |vin|
      NotionStruct.select(vin["obj"], vin["query"])
    })
  end

  def test_select_operators
    @runsetflags.call(@spec["select"]["operators"], {}, lambda { |vin|
      NotionStruct.select(vin["obj"], vin["query"])
    })
  end

  def test_select_edge
    @runsetflags.call(@spec["select"]["edge"], {}, lambda { |vin|
      NotionStruct.select(vin["obj"], vin["query"])
    })
  end

  def test_select_alts
    @runsetflags.call(@spec["select"]["alts"], {}, lambda { |vin|
      NotionStruct.select(vin["obj"], vin["query"])
    })
  end

  # --- json-builder tests ---

  def test_json_builder
    assert deep_equal(NotionStruct.jm("a", 1), { "a" => 1 })
    assert deep_equal(NotionStruct.jm("a", 1, "b", 2), { "a" => 1, "b" => 2 })
    assert deep_equal(NotionStruct.jt(1, 2, 3), [1, 2, 3])
    assert deep_equal(NotionStruct.jt(), [])
  end

end
