#!/usr/bin/env ruby

require "find"
require "json"
require "optparse"
require "pathname"
require "yaml"

module IonPolicyRegistry
  TRADE_POLICY_CATEGORIES = %w[return warranty].freeze
  REQUIRED_POLICY_FIELDS = %w[iri version status displayText].freeze
  LOGISTICS_REQUIRED_FIELDS = %w[
    category versionEffectiveFrom applicableCategories applicableResourceTypes
    regulatoryBasis sourceProvenance supersededBy deprecatedAt
  ].freeze
  SETTLEMENT_BASES = %w[
    ON_CONFIRMATION AFTER_SHIPMENT AFTER_DELIVERY AFTER_RETURN_WINDOW
  ].freeze
  TAXONOMY_REQUIRED_FIELDS = %w[
    displayName owner sourceVersion sourceUrl sourceCommit license supersededBy
  ].freeze
  ISO_8601_DURATION = /\AP(?=\d|T\d)(?:\d+Y)?(?:\d+M)?(?:\d+W)?(?:\d+D)?(?:T(?=\d)(?:\d+H)?(?:\d+M)?(?:\d+(?:\.\d+)?S)?)?\z/.freeze

  module_function

  def build(repository_root)
    root = Pathname.new(File.expand_path(repository_root))
    policies = []
    errors = []
    seen = {}

    policy_source_paths(root).each do |path|
      YAML.load_stream(File.read(path).delete_prefix("\uFEFF")).compact.each do |document|
        unless document.is_a?(Hash)
          errors << "#{relative(root, path)}: policy document must be an object"
          next
        end

        missing = REQUIRED_POLICY_FIELDS.reject { |field| document.key?(field) }
        unless missing.empty?
          errors << "#{relative(root, path)}: missing #{missing.join(', ')}"
          next
        end

        iri = document["iri"]
        errors << "duplicate policy IRI: #{iri}" if seen[iri]
        seen[iri] = path
        display = document["displayText"]
        errors << "#{iri}: missing displayText.id" unless display.is_a?(Hash) && display["id"]
        category_dir = Pathname.new(path).relative_path_from(root.join("policies")).each_filename.first
        relative_path = relative(root, path)
        sector = document["sector"] || (relative_path.include?("/trade/") || TRADE_POLICY_CATEGORIES.include?(category_dir) ? "trade" : "cross-sector")
        validate_logistics_document(document, relative_path, category_dir, errors) if sector == "logistics"
        policy = {
          "iri" => iri,
          "category" => document["category"] || category_dir.upcase.tr("-", "_"),
          "subCategory" => document["subCategory"],
          "version" => document["version"],
          "status" => document["status"],
          "versionEffectiveFrom" => document["versionEffectiveFrom"],
          "displayText" => { "id" => display["id"], "en" => display["en"] || "" },
          "applicableCategories" => document["applicableCategories"] || [],
          "applicableResourceTypes" => document["applicableResourceTypes"] || [],
          "regulatoryBasis" => document["regulatoryBasis"] || [],
          "supersededBy" => document["supersededBy"],
          "deprecatedAt" => document["deprecatedAt"],
          "sector" => sector,
          "docPath" => relative_path
        }
        if document.key?("applicableCrcs")
          applicable_crcs = document["applicableCrcs"]
          unless applicable_crcs.is_a?(Array) && applicable_crcs.all? { |crc| crc.is_a?(String) && crc.match?(/\ATRC-[a-z0-9]+(?:-[a-z0-9]+)*\z/) }
            errors << "#{relative_path}: applicableCrcs must be an array of TRC-* codes"
          end
          errors << "#{relative_path}: applicableCrcs must not contain duplicates" if applicable_crcs.is_a?(Array) && applicable_crcs.uniq.length != applicable_crcs.length
          policy["applicableCrcs"] = applicable_crcs
        end
        if policy["category"] == "TAG"
          validate_tag_document(document, relative_path, errors)
          policy["definition"] = document["definition"]
          policy["maxValidityDays"] = document["maxValidityDays"]
          policy["comparisonScope"] = document["comparisonScope"] if document.key?("comparisonScope")
          policy["sellerAttested"] = document["sellerAttested"]
          policy["verifiedByIon"] = document["verifiedByIon"]
        end
        if policy["category"] == "SETTLEMENT"
          validate_settlement_document(document, relative_path, errors)
          policy["settlementBasis"] = document["settlementBasis"]
          policy["settlementWindow"] = document["settlementWindow"]
        end
        if policy["category"] == "TAXONOMY"
          validate_taxonomy_document(document, relative_path, errors)
          %w[displayName owner sourceVersion sourceUrl sourceCommit license].each do |field|
            policy[field] = document[field]
          end
        end
        policies << policy
      end
    rescue Psych::SyntaxError => e
      errors << "#{relative(root, path)}: #{e.message.lines.first.strip}"
    end

    policies.sort_by! { |policy| policy["iri"] }
    by_category = policies.group_by { |policy| policy["category"] }.transform_values(&:length)
    by_sector = policies.group_by { |policy| policy["sector"] }.transform_values(&:length)
    registry = {
      "_generated" => "Do not edit directly. Run tools/policies/generate_registry.rb --write.",
      "_scheme" => "ion://policy/{category}.{sector-or-scope}.{variant-name}",
      "_alternateSchemes" => {
        "TAXONOMY" => "ion://policy/taxonomy/{taxonomy-version}"
      },
      "version" => "2.0.0",
      "totalPolicies" => policies.length,
      "byCategory" => by_category,
      "bySector" => by_sector,
      "policies" => policies
    }
    [root.join("policies/registry.json"), registry, errors]
  end

  def validate_logistics_document(document, relative_path, category_dir, errors)
    missing = LOGISTICS_REQUIRED_FIELDS.reject { |field| document.key?(field) }
    errors << "#{relative_path}: missing Logistics metadata #{missing.join(', ')}" unless missing.empty?
    expected_category = category_dir.upcase.tr("-", "_")
    errors << "#{relative_path}: category must be #{expected_category}" unless document["category"] == expected_category
    errors << "#{relative_path}: Logistics status must be draft, ratified, or deprecated" unless %w[draft ratified deprecated].include?(document["status"])
    if document["status"] == "draft" && document["versionEffectiveFrom"]
      errors << "#{relative_path}: draft policy must not have versionEffectiveFrom"
    end
    unless document["applicableCategories"].is_a?(Array) && document["applicableCategories"].include?("logistics")
      errors << "#{relative_path}: applicableCategories must include logistics"
    end
    errors << "#{relative_path}: applicableResourceTypes must be an array" unless document["applicableResourceTypes"].is_a?(Array)
    errors << "#{relative_path}: regulatoryBasis must be an array" unless document["regulatoryBasis"].is_a?(Array)
    provenance = document["sourceProvenance"]
    unless provenance.is_a?(Hash) && %w[repository commit path legacyId].all? { |field| provenance[field].is_a?(String) && !provenance[field].empty? }
      errors << "#{relative_path}: sourceProvenance must contain repository, commit, path, and legacyId"
    end
  end

  def validate_tag_document(document, relative_path, errors)
    definition = document["definition"]
    unless definition.is_a?(Hash) && definition["id"].is_a?(String) && !definition["id"].empty? &&
           definition["en"].is_a?(String) && !definition["en"].empty?
      errors << "#{relative_path}: TAG definition must contain non-empty id and en text"
    end
    unless document["maxValidityDays"].is_a?(Integer) && document["maxValidityDays"].positive?
      errors << "#{relative_path}: TAG maxValidityDays must be a positive integer"
    end
    errors << "#{relative_path}: TAG sellerAttested must be true" unless document["sellerAttested"] == true
    errors << "#{relative_path}: TAG verifiedByIon must be false" unless document["verifiedByIon"] == false
    if document.key?("comparisonScope") && document["comparisonScope"] != "SAME_CRC"
      errors << "#{relative_path}: TAG comparisonScope must be SAME_CRC when present"
    end
  end

  def validate_settlement_document(document, relative_path, errors)
    basis = document["settlementBasis"]
    window = document["settlementWindow"]
    errors << "#{relative_path}: settlementBasis must be a supported SettlementBasis" unless SETTLEMENT_BASES.include?(basis)
    unless window.is_a?(String) && window.match?(ISO_8601_DURATION)
      errors << "#{relative_path}: settlementWindow must be an ISO 8601 duration"
    end
  end

  def validate_taxonomy_document(document, relative_path, errors)
    missing = TAXONOMY_REQUIRED_FIELDS.reject { |field| document.key?(field) }
    errors << "#{relative_path}: missing taxonomy metadata #{missing.join(', ')}" unless missing.empty?
    iri = document["iri"]
    unless iri.is_a?(String) && iri.start_with?("ion://policy/taxonomy/") && iri.length > "ion://policy/taxonomy/".length
      errors << "#{relative_path}: taxonomy IRI must start with ion://policy/taxonomy/"
    end
    errors << "#{relative_path}: taxonomy status must be approved or deprecated" unless %w[approved deprecated].include?(document["status"])
    errors << "#{relative_path}: sourceUrl must be an HTTPS URL" unless document["sourceUrl"].is_a?(String) && document["sourceUrl"].start_with?("https://")
    errors << "#{relative_path}: sourceCommit must be a 40-character lowercase SHA" unless document["sourceCommit"].to_s.match?(/\A[0-9a-f]{40}\z/)
    license = document["license"]
    unless license.is_a?(Hash) && license["name"].is_a?(String) && !license["name"].empty? &&
           license["url"].is_a?(String) && license["url"].start_with?("https://")
      errors << "#{relative_path}: license must contain name and HTTPS url"
    end
  end

  def relative(root, path)
    Pathname.new(path).relative_path_from(root).to_s
  end

  def policy_source_paths(root)
    policies_root = root.join("policies")
    return [] unless policies_root.directory?

    paths = []
    Find.find(policies_root.to_s) do |path|
      next unless File.file?(path) && File.extname(path) == ".yaml"

      parts = Pathname.new(path).relative_path_from(root).each_filename.to_a
      paths << path if parts.first == "policies" && parts.include?("v1")
    end
    paths.sort
  end
end

if $PROGRAM_NAME == __FILE__
  options = { write: false }
  OptionParser.new do |parser|
    parser.on("--write", "Write the deterministic policy registry") { options[:write] = true }
  end.parse!(ARGV)
  repository_root = ARGV.fetch(0, ".")
  path, registry, errors = IonPolicyRegistry.build(repository_root)
  rendered = JSON.pretty_generate(registry) + "\n"
  if options[:write]
    path.dirname.mkpath
    path.write(rendered)
    puts "generated #{path}: #{registry['totalPolicies']} entries"
  elsif !path.file?
    errors << "generated registry is missing: #{path}"
  elsif path.read != rendered
    errors << "generated registry is stale: #{path}"
  else
    puts "generated registry is current: #{path}"
  end
  unless errors.empty?
    errors.each { |failure| warn "ERROR: #{failure}" }
    exit 1
  end
end
