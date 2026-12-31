require "date"
require "minitest/autorun"
require "time"
require "yaml"

class AddOnCompatibilityTest < Minitest::Test
  def test_release3_requires_an_explicit_add_on_type
    repository_root = File.expand_path("../../..", __dir__)
    core_path = File.join(repository_root, "releases/release3/schema/core/api/v2.0.0/ion-beckn.yaml")
    core = YAML.safe_load(File.read(core_path), permitted_classes: [Date, Time], aliases: true)
    schemas = core.fetch("components").fetch("schemas")
    assert_equal "#/components/schemas/AddOn", schemas.dig("Offer", "properties", "addOns", "items", "$ref")

    add_on = schemas.fetch("AddOn")
    assert_equal ["type"], add_on.fetch("required")
    branches = add_on.fetch("oneOf")
    assert_equal 2, branches.length
    guards = branches.to_h do |branch|
      reference, guard = branch.fetch("allOf")
      [reference.fetch("$ref"), guard]
    end
    assert_equal({"properties" => {"type" => {"enum" => ["Resource"]}}}, guards.fetch("#/components/schemas/Resource"))
    assert_equal({"properties" => {"type" => {"enum" => ["Offer"]}}}, guards.fetch("#/components/schemas/Offer"))
    refute_includes schemas.fetch("Offer").fetch("required"), "resourceIds"
  end
end
