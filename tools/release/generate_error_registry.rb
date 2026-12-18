#!/usr/bin/env ruby

require "date"
require "json"
require "optparse"
require "pathname"
require "yaml"

module IonReleaseErrorRegistry
  module_function

  def build(repository_or_release_root)
    root = Pathname.new(File.expand_path(repository_or_release_root))
    [build_error_registry(root)]
  end

  def build_error_registry(root)
    errors = []
    sources = {
      "trade" => ["errors/trade.yaml", /\AION-A\d{4,}\z/],
      "logistics" => ["errors/logistics.yaml", /\AION-B\d{4,}\z/]
    }
    entries_by_sector = {}

    sources.each do |sector, (relative_path, code_pattern)|
      path = root.join(relative_path)
      entries = YAML.safe_load(File.read(path), permitted_classes: [Date, Time], aliases: true)
      unless entries.is_a?(Array)
        errors << "#{relative_path}: top level must be an array"
        entries = []
      end
      entries.each do |entry|
        errors << "#{relative_path}: every entry must be an object" unless entry.is_a?(Hash)
        next unless entry.is_a?(Hash)

        errors << "invalid #{sector.capitalize} error code: #{entry['code']}" unless entry["code"].to_s.match?(code_pattern)
        errors << "#{entry['code']}: sector must be #{sector}" unless entry["sector"] == sector
      end
      entries_by_sector[sector] = entries
    end

    entries = sources.keys.flat_map { |sector| entries_by_sector.fetch(sector) }
    codes = entries.map { |entry| entry["code"] }
    codes.group_by { |code| code }.select { |_, values| values.length > 1 }.each_key do |code|
      errors << "duplicate error code: #{code}"
    end
    release_local = root.join("release.yaml").file?
    protocol_source = "errors/beckn.yaml"
    protocol_errors = []
    protocol_metadata = nil
    unless release_local
      protocol_document = YAML.safe_load(
        File.read(root.join(protocol_source)),
        permitted_classes: [Date, Time],
        aliases: true
      )
      unless protocol_document.is_a?(Hash) && protocol_document["errors"].is_a?(Array)
        errors << "#{protocol_source}: top level must be an object with an errors array"
        protocol_document = {}
      end

      protocol_metadata = protocol_document.reject { |key, _| key == "errors" }
      protocol_errors = Array(protocol_document["errors"])
      protocol_errors.each do |entry|
        errors << "#{protocol_source}: every entry must be an object" unless entry.is_a?(Hash)
        next unless entry.is_a?(Hash)

        code = entry["code"].to_s
        prefix = code.split("_", 2).first
        errors << "invalid Beckn error code: #{code}" unless code.match?(/\A(?:CTX|AUT|SCH|NET|BIZ|POL)_[A-Z0-9_]+\z/)
        errors << "#{code}: title must be a non-empty string" unless entry["title"].is_a?(String) && !entry["title"].empty?
        unless entry["description"].is_a?(String) && !entry["description"].empty?
          errors << "#{code}: description must be a non-empty string"
        end
        errors << "#{code}: layer must match its code prefix" unless entry["layer"] == {
          "CTX" => "context",
          "AUT" => "authentication",
          "SCH" => "schema",
          "NET" => "network",
          "BIZ" => "business",
          "POL" => "policy"
        }[prefix]
      end

      protocol_codes = protocol_errors.select { |entry| entry.is_a?(Hash) }.map { |entry| entry["code"] }
      protocol_codes.group_by { |code| code }.select { |_, values| values.length > 1 }.each_key do |code|
        errors << "duplicate Beckn error code: #{code}"
      end

      source_ref = protocol_document["source_ref"].to_s
      source_match = source_ref.match(
        %r{\Ahttps://schema\.ion\.id/(release\d+)/(schema/.+\.ya?ml)#/components/schemas/ErrorCode\z}
      )
      unless source_match
        errors << "#{protocol_source}: source_ref must identify a release-qualified ErrorCode schema"
      end
      enum_codes = []
      if source_match
        contract_path = root.join("releases", source_match[1], source_match[2])
        contract = YAML.safe_load(File.read(contract_path), permitted_classes: [Date, Time], aliases: true)
        enum_codes = contract.dig("components", "schemas", "ErrorCode", "enum")
        unless enum_codes.is_a?(Array)
          errors << "#{contract_path.relative_path_from(root)}: ErrorCode enum is missing"
          enum_codes = []
        end
      end
      (protocol_codes - enum_codes).each { |code| errors << "#{protocol_source}: code is not in the ErrorCode enum: #{code}" }
      (enum_codes - protocol_codes).each { |code| errors << "#{protocol_source}: ErrorCode enum code is not catalogued: #{code}" }
      errors << "#{protocol_source}: codes must follow ErrorCode enum order" unless protocol_codes == enum_codes
      entries.each do |entry|
        next unless entry.is_a?(Hash) && entry.key?("protocol_code")

        unless protocol_codes.include?(entry["protocol_code"])
          errors << "#{entry['code']}: protocol_code is not in the Beckn ErrorCode catalogue: #{entry['protocol_code']}"
        end
      end
    end

    command_argument = release_local ? " releases/#{root.basename}" : ""
    registry = {
      "_generated" => "Do not edit directly. Run tools/release/generate_error_registry.rb --write#{command_argument}.",
      "_sources" => (release_local ? sources.values.map(&:first) : [protocol_source, *sources.values.map(&:first)]),
      "version" => release_local ? "2.0.0" : "2.1.0",
      "sectors" => sources.keys,
      "count" => entries.length,
      "bySector" => entries_by_sector.transform_values(&:length),
      "errors" => entries
    }
    unless release_local
      registry["protocolErrorCount"] = protocol_errors.length
      registry["protocol"] = protocol_metadata
      registry["protocolErrors"] = protocol_errors
    end
    [root.join("errors/registry.json"), registry, errors]
  rescue Errno::ENOENT, Psych::SyntaxError => e
    [root.join("errors/registry.json"), {}, [e.message.lines.first.strip]]
  end

end

if $PROGRAM_NAME == __FILE__
  options = { write: false }
  OptionParser.new do |parser|
    parser.on("--write", "Write deterministic registry files") { options[:write] = true }
  end.parse!(ARGV)
  registry_root = ARGV.fetch(0, ".")
  failures = []
  IonReleaseErrorRegistry.build(registry_root).each do |path, registry, errors|
    failures.concat(errors)
    rendered = JSON.pretty_generate(registry) + "\n"
    if options[:write]
      path.dirname.mkpath
      path.write(rendered)
      puts "generated #{path}: #{registry['totalPolicies'] || registry['count']} entries"
    elsif !path.file?
      failures << "generated registry is missing: #{path}"
    elsif path.read != rendered
      failures << "generated registry is stale: #{path}"
    else
      puts "generated registry is current: #{path}"
    end
  end
  unless failures.empty?
    failures.each { |failure| warn "ERROR: #{failure}" }
    exit 1
  end
end
