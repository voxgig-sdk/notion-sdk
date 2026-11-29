<?php
declare(strict_types=1);

// Database entity test

require_once __DIR__ . '/../notion_sdk.php';
require_once __DIR__ . '/Runner.php';

use PHPUnit\Framework\TestCase;
use Voxgig\Struct\Struct as Vs;

class DatabaseEntityTest extends TestCase
{
    // main.kit.test.live.strict is true (the default is true): a live
    // request that fails, or a live test missing an input it needs,
    // fails the test.
    // An account with no record for a test to read skips it either way.
    private const LIVE_STRICT = true;

    public function test_create_instance(): void
    {
        $testsdk = NotionSDK::test(null, null);
        $ent = $testsdk->Database(null);
        $this->assertNotNull($ent);
    }

    public function test_validate(): void
    {
        $cfg = NotionConfig::shared_config();
        if (!isset($cfg["feature"]["validate"])) {
            $this->markTestSkipped('feature not present in this SDK: validate');
        }
        $client = NotionSDK::test(null, ["feature" => ["validate" => ["active" => true]]]);
        $err = null;
        try {
            $client->Database(null)->load(["id" => 1], null);
        } catch (\Throwable $e) {
            $err = $e;
        }
        $this->assertSame('validate_failed', $err->sdk_code ?? null);
    }

    public function test_basic_flow(): void
    {
        $setup = database_basic_setup(null);
        // Per-op sdk-test-control.json skip.
        $_live = !empty($setup["live"]);
        foreach (["create", "update", "load"] as $_op) {
            [$_shouldSkip, $_reason] = Runner::is_control_skipped("entityOp", "database." . $_op, $_live ? "live" : "unit");
            if ($_shouldSkip) {
                $this->markTestSkipped($_reason ?? "skipped via sdk-test-control.json");
                return;
            }
        }
        if (!empty($setup["live"]) && getenv('VOXGIG_GETONLY_GUARD') === "TRUE") {
            fwrite(STDOUT, 'LIVE STEP {"id":"database.create.0","state":"excluded","attempted":false,"reason":"GET-only live run: needs POST /databases"}' . "\n");
            fwrite(STDOUT, 'LIVE STEP {"id":"database.update.1","state":"excluded","attempted":false,"reason":"GET-only live run: needs PATCH /databases/{id}"}' . "\n");
            fwrite(STDOUT, 'LIVE STEP {"id":"database.load.2","state":"excluded","attempted":false,"reason":"GET-only live run: reads a record only database.create.0 gives"}' . "\n");
            $this->markTestSkipped('Live coverage incomplete: database.create.0 excluded (GET-only live run: needs POST /databases); database.update.1 excluded (GET-only live run: needs PATCH /databases/{id}); database.load.2 excluded (GET-only live run: reads a record only database.create.0 gives)');
        }

        $client = $setup["client"];

        if (!empty($setup["live"])) {
            Runner::live_pace();
        }
        // CREATE
        $database_ref01_ent = $client->Database(null);
        $database_ref01_data = Helpers::to_map(Vs::getprop(
            Vs::getpath($setup["data"], "new.database"), "database_ref01"));

        $database_ref01_data_result = $database_ref01_ent->create($database_ref01_data, null);
        $database_ref01_data = Helpers::to_map(is_object($database_ref01_data_result) && method_exists($database_ref01_data_result, 'data_get') ? $database_ref01_data_result->data_get() : $database_ref01_data_result);
        $this->assertNotNull($database_ref01_data);
        $this->assertNotNull($database_ref01_data["id"]);

        if (!empty($setup["live"])) {
            Runner::live_pace();
        }
        // UPDATE
        $database_ref01_data_up0_up = [
            "id" => $database_ref01_data["id"],
        ];

        $database_ref01_markdef_up0_name = "created_time";
        $database_ref01_markdef_up0_value = "Mark01-database_ref01_" . $setup["now"];
        $database_ref01_data_up0_up[$database_ref01_markdef_up0_name] = $database_ref01_markdef_up0_value;

        $database_ref01_resdata_up0_result = $database_ref01_ent->update($database_ref01_data_up0_up, null);
        $database_ref01_resdata_up0 = Helpers::to_map(is_object($database_ref01_resdata_up0_result) && method_exists($database_ref01_resdata_up0_result, 'data_get') ? $database_ref01_resdata_up0_result->data_get() : $database_ref01_resdata_up0_result);
        $this->assertNotNull($database_ref01_resdata_up0);
        $this->assertTrue(Runner::live_same_id($database_ref01_resdata_up0["id"] ?? null, $database_ref01_data_up0_up["id"]));
        $this->assertEquals($database_ref01_resdata_up0[$database_ref01_markdef_up0_name], $database_ref01_markdef_up0_value);

        if (!empty($setup["live"])) {
            Runner::live_pace();
        }
        // LOAD
        $database_ref01_match_dt0 = [
            "id" => $database_ref01_data["id"],
        ];
        $database_ref01_data_dt0_loaded = $database_ref01_ent->load($database_ref01_match_dt0, null);
        $database_ref01_data_dt0_load_result = Helpers::to_map(is_object($database_ref01_data_dt0_loaded) && method_exists($database_ref01_data_dt0_loaded, 'data_get') ? $database_ref01_data_dt0_loaded->data_get() : $database_ref01_data_dt0_loaded);
        $this->assertNotNull($database_ref01_data_dt0_load_result);
        $this->assertTrue(Runner::live_same_id($database_ref01_data_dt0_load_result["id"] ?? null, $database_ref01_data["id"]));

    }
}

function database_basic_setup($extra)
{
    Runner::load_env_local();

    $entity_data_file = __DIR__ . '/../../.sdk/test/entity/database/DatabaseTestData.json';
    $entity_data_source = file_get_contents($entity_data_file);
    $entity_data = json_decode($entity_data_source, true);

    $options = [];
    $options["entity"] = $entity_data["existing"];

    $client = NotionSDK::test($options, $extra);

    // Generate idmap.
    $idmap = [];
    foreach (["database01", "database02", "database03"] as $k) {
        $idmap[$k] = strtoupper($k);
    }

    // Whether *_ENTID supplied the idmap, read before env_override consumes
    // it: without it, the ids a live flow binds are the fixture's synthetic ones.
    $entid_env_raw = getenv("NOTION_TEST_DATABASE_ENTID");
    $idmap_overridden = $entid_env_raw !== false && str_starts_with(trim($entid_env_raw), "{");

    $env = Runner::env_override([
        "NOTION_TEST_DATABASE_ENTID" => $idmap,
        "NOTION_TEST_LIVE" => "FALSE",
        "NOTION_TEST_EXPLAIN" => "FALSE",
        "NOTION_APIKEY" => "",
    ]);

    $idmap_resolved = Helpers::to_map(
        $env["NOTION_TEST_DATABASE_ENTID"]);
    if ($idmap_resolved === null) {
        $idmap_resolved = Helpers::to_map($idmap);
    }

    if ($env["NOTION_TEST_LIVE"] === "TRUE") {
        $merged_opts = Vs::merge([
            // FIRST, so the generated fields below win: sdk-test-control.json's
            // test.client.options adds to the live client, it does not redirect it.
            Runner::live_client_options(),
            [
                "apikey" => $env["NOTION_APIKEY"],
            ],
            // ismap, not a plain "?? []" default: an empty PHP array is a
            // LIST, and a non-map later entry REPLACES the accumulated map in
            // merge - so the no-extras call discarded live_client_options()
            // and the apikey/server map above it.
            Vs::ismap($extra) ? $extra : new \stdClass(),
        ]);
        // "?? []" because merge legitimately answers with a stdClass when every
        // contributing entry is an EMPTY map - an SDK with no apikey and no
        // server variables generates an empty middle entry, so that is the
        // common case, not the edge one. to_map returns null for a non-array by
        // design, and the constructor takes a non-nullable array, so without the
        // fallback every such SDK died on "must be of type array, null given"
        // the moment live mode was switched on. Offline mode never reaches this
        // branch, which is why the offline suite stayed green.
        $client = new NotionSDK(Helpers::to_map($merged_opts) ?? []);
    }

    $live = $env["NOTION_TEST_LIVE"] === "TRUE";
    return [
        "client" => $client,
        "data" => $entity_data,
        "idmap" => $idmap_resolved,
        "env" => $env,
        "explain" => $env["NOTION_TEST_EXPLAIN"] === "TRUE",
        "live" => $live,
        "synthetic_only" => $live && !$idmap_overridden,
        "now" => (int)(microtime(true) * 1000),
    ];
}
