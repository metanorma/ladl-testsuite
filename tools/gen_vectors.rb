# frozen_string_literal: true

# Vector generator: runs the Ruby reference (metanorma/ladl) over a
# testsuite vector document and emits the expected labels map.
#
# Usage: bundle exec ruby gen_vectors.rb <profile.yaml> <document.json>
#        <expected-out.json> [labels-json]
#
# The document JSON: { "root": { type, id, context?, children? } }.
# The optional labels JSON is the host i18n vocabulary handed to
# Runtime::Engine#new(labels:).

require "ladl"
require "json"

def build(node)
  Ladl::ContentElement.new(
    id: node["id"],
    type: node["type"],
    label_context: node["context"],
    children: (node["children"] || []).map { |child| build(child) },
  )
end

profile_path, document_path, out_path, labels_path = ARGV
labels_path = nil if labels_path.to_s.empty?
profile = Ladl::ProfileLoader.load_file(profile_path)
root = build(JSON.parse(File.read(document_path))["root"])
labels = labels_path ? JSON.parse(File.read(labels_path)) : {}
result = Ladl::Runtime::Engine.new(profile, labels: labels).label(root)
labeled = result.labels_by_element_id
out = labeled.transform_values do |label|
  { "assignment" => label.value, "reference" => label.global_value }
end
File.write(out_path, JSON.pretty_generate(out))
warn "labeled #{labeled.size} elements -> #{out_path}"
