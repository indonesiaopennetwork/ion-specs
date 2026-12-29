# frozen_string_literal: true

require "fileutils"
require "json"
require "minitest/autorun"
require "stringio"
require "tmpdir"
require_relative "../lib/ion_postman"

module FixtureRepository
  def with_repository
    Dir.mktmpdir do |root|
      releases = File.join(root, "releases")
      yield root, releases
    end
  end

  def write_example(releases, release:, sector: "trade", kind: "patterns", flow: "storefront", version: "v1", name:, action:, metadata: true)
    directory = File.join(releases, release, "flows", sector, kind, flow, version, "examples")
    FileUtils.mkdir_p(directory)
    payload = {
      "context" => { "action" => action },
      "message" => { "example" => name }
    }
    if action == "catalog/publish"
      payload["message"] = {
        "catalogs" => [
          { "bppId" => "source-bpp", "bppUri" => "https://source.example/bpp" }
        ],
        "publishDirectives" => [
          { "catalogId" => "catalog-1", "visibleTo" => ["source-network"] },
          { "catalogId" => "catalog-2" }
        ]
      }
    end
    payload["_meta"] = { "description" => "Description for #{name}" } if metadata
    path = File.join(directory, "#{name}.json")
    File.write(path, "#{JSON.pretty_generate(payload)}\n")
    path
  end

  def seed_examples(releases)
    write_example(releases, release: "release2", name: "select", action: "select")
    write_example(releases, release: "release2", name: "on_select", action: "on_select")
    write_example(releases, release: "release2", name: "publish_catalog", action: "catalog/publish")
    write_example(
      releases,
      release: "release1",
      kind: "variants",
      flow: "cancellation",
      name: "cancel_partial",
      action: "cancel"
    )
  end

  def write_shared_example(flows, sector: "trade", kind: "patterns", flow: "storefront", version: "v1", name:, action:)
    directory = File.join(flows, sector, kind, flow, version, "examples")
    FileUtils.mkdir_p(directory)
    path = File.join(directory, "#{name}.json")
    File.write(path, JSON.pretty_generate("context" => { "action" => action }, "message" => {}))
    path
  end

  def item_at(collection, *names)
    names.reduce(collection) do |parent, name|
      parent.fetch("item").find { |item| item.fetch("name") == name } || flunk("missing item #{name}")
    end
  end

  def request_items(items)
    items.flat_map do |item|
      item.key?("request") ? [item] : request_items(item.fetch("item", []))
    end
  end
end
