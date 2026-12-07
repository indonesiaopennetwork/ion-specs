#!/usr/bin/env ruby

require "open3"
require "pathname"
require "yaml"

publication = ARGV.delete("--publication")
release_root = Pathname.new(File.expand_path(ARGV.fetch(0, "releases/release1")))
repository_root = Pathname.new(File.expand_path("../..", __dir__))
release_name = release_root.basename.to_s

unless release_root.directory?
  warn "release directory does not exist: #{release_root}"
  exit 2
end

begin
  release_manifest = YAML.safe_load(File.read(release_root.join("release.yaml")), aliases: true)
  manifest_status = release_manifest["status"]
  publication ||= manifest_status == "published"
rescue Psych::SyntaxError
  release_manifest = {}
  # The manifest validation command below reports the actionable parse error.
end

commands = [
  ["Specification tool tests", ["ruby", "-Itools/release/tests", "-Itools/policies/tests", "-Itools/rego/tests", "-e", 'Dir["tools/{policies,release,rego}/tests/*_test.rb"].sort.each { |file| require File.expand_path(file) }']],
  ["Published release immutability", ["ruby", "tools/release/validate_release_immutability.rb", "releases"]],
  ["Manifest", ["ruby", "tools/release/validate_manifest.rb", release_root.join("release.yaml").to_s]],
  ["Release scope", ["ruby", "tools/release/validate_release_scope.rb", release_root.to_s]],
  ["Shared policy registry", ["ruby", "tools/policies/generate_registry.rb", repository_root.to_s]],
  ["Logistics policy migration map", ["ruby", "tools/policies/validate_logistics_policy_map.rb", repository_root.to_s]],
  ["Generated error registry", ["ruby", "tools/release/generate_error_registry.rb", release_root.to_s]],
  ["Recorded artifact inventory", ["ruby", "tools/release/record_artifact_checksums.rb", release_root.to_s]],
  ["Artifact checksums", ["ruby", "tools/release/validate_artifact_checksums.rb", release_root.to_s]],
  ["Public release URLs", ["ruby", "tools/release/validate_public_urls.rb", release_root.to_s]],
  ["Offline references", ["ruby", "tools/release/validate_offline_refs.rb", release_root.to_s]]
]

if release_manifest.fetch("schemaVersion", 1) >= 2 && release_root.join("rules").directory?
  opa = ENV.fetch("ION_OPA", "opa")
  insertion = commands.index { |label, _command| label == "Shared policy registry" }
  commands.insert(
    insertion,
    ["Taxonomy runtime data", ["ruby", "tools/release/generate_taxonomy_runtime_data.rb", release_root.to_s]],
    ["Policy CRC applicability", ["ruby", "tools/release/validate_policy_applicability.rb", release_root.to_s]],
    ["Rego source and metadata", ["ruby", "tools/rego/validate_sources.rb", "--opa", opa, release_root.to_s]],
    ["Generated Rego registry", ["ruby", "tools/rego/generate_registry.rb", release_root.to_s]],
    ["Rego unit and smoke tests", ["ruby", "tools/rego/validate_scaffold.rb", "--opa", opa, release_root.to_s]],
    ["Signed Rego bundle", ["ruby", "tools/rego/verify_bundle.rb", "--opa", opa, release_root.to_s]]
  )
end

channels_path = repository_root.join("releases/channels.yaml")
if publication || channels_path.file?
  channel_command = ["ruby", "tools/release/validate_channels.rb"]
  channel_command.concat(["--require-channel", release_name]) if publication
  channel_command << channels_path.to_s
  commands.insert(2, ["Release channels", channel_command])
end

if ENV["ION_IMMUTABILITY_BASE"] && !ENV["ION_IMMUTABILITY_BASE"].empty?
  commands[1][1].insert(2, "--against", ENV["ION_IMMUTABILITY_BASE"])
end

path_map = repository_root.join("tools/release/#{release_name}-path-map.json")
commands.insert(2, ["Release path map", ["ruby", "tools/release/validate_path_map.rb", "--require-targets", path_map.to_s]]) if path_map.file?
commands << ["Trade connections", ["ruby", "tools/release/validate_trade_connections.rb", release_root.to_s]]
logistics_schema = release_root.join("schema/extension/logistics")
if logistics_schema.directory?
  commands << ["Logistics performance states", ["ruby", "tools/release/validate_logistics_performance_states.rb", release_root.to_s]]
  commands << ["Logistics connections", ["ruby", "tools/release/validate_logistics_connections.rb", release_root.to_s]]
  commands << ["Logistics errors", ["ruby", "tools/release/validate_logistics_errors.rb", release_root.to_s]]
end
if publication
  commands << ["Publication manifest gate", ["ruby", "tools/release/validate_manifest.rb", "--require-published", release_root.join("release.yaml").to_s]]
end

failed = []
commands.each do |label, command|
  puts "\n== #{label} =="
  stdout, stderr, status = Open3.capture3(*command, chdir: repository_root.to_s)
  print stdout
  warn stderr unless stderr.empty?
  failed << label unless status.success?
end

if failed.empty?
  puts "\nRelease validation passed: #{release_root}"
else
  warn "\nRelease validation failed: #{failed.join(', ')}"
  exit 1
end
