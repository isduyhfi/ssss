#!/usr/bin/env ruby
require "yaml"
require "pathname"
require "rexml/document"

root = Pathname.new(ENV.fetch("CM_BUILD_DIR", Dir.pwd)).expand_path
Dir.chdir(root)
spec_path = root.join("project.yml")
abort("ERROR: project.yml not found at #{spec_path}") unless spec_path.file?

begin
  spec = YAML.load_file(spec_path.to_s)
rescue Psych::Exception => e
  abort("ERROR: project.yml YAML parse failed: #{e.message}")
end

targets = spec["targets"]
abort("ERROR: project.yml has no targets mapping") unless targets.is_a?(Hash) && !targets.empty?
errors = []

# The app and ReplayKit extension must each point to a real, checked-in plist.
{"YoujinMahjongAI" => "App/Info.plist", "YoujinBroadcastExtension" => "BroadcastExtension/Info.plist"}.each do |name, expected|
  target = targets[name]
  if !target.is_a?(Hash)
    errors << "required target #{name} is missing"
    next
  end
  info = target["info"]
  unless info.is_a?(Hash) && info["path"].is_a?(String) && !info["path"].strip.empty?
    errors << "target #{name}: info.path is missing/empty; expected info: { path: #{expected.inspect} }"
    next
  end
  errors << "target #{name}: info.path must be #{expected.inspect}, got #{info['path'].inspect}" unless info["path"] == expected
  plist_path = root.join(info["path"])
  if !plist_path.file?
    errors << "target #{name}: plist file not found: #{info['path']}"
  else
    begin
      xml = REXML::Document.new(plist_path.read)
      errors << "target #{name}: plist XML has no plist root" unless xml.root&.name == "plist"
      if name == "YoujinBroadcastExtension"
        errors << "target #{name}: Info.plist must contain NSExtension dictionary" unless xml.elements["/plist/dict/key[text()='NSExtension']"]
      end
    rescue REXML::ParseException => e
      errors << "target #{name}: invalid plist XML: #{e.message}"
    end
  end
end

targets.each do |target_name, target|
  next unless target.is_a?(Hash)
  sources = target["sources"]
  unless sources.is_a?(Array) && !sources.empty?
    errors << "target #{target_name}: sources must be a non-empty list"
    next
  end
  sources.each_with_index do |source, index|
    unless source.is_a?(Hash) && source["path"].is_a?(String) && !source["path"].strip.empty?
      errors << "target #{target_name} sources[#{index}]: expected { path: '...' }, got #{source.inspect}"
      next
    end
    source_path = root.join(source["path"])
    errors << "target #{target_name} sources[#{index}]: directory not found: #{source['path']}" unless source_path.directory?
  end
end

schemes = spec["schemes"]
errors << "schemes mapping is missing" unless schemes.is_a?(Hash) && !schemes.empty?
if schemes.is_a?(Hash)
  schemes.each do |scheme_name, scheme|
    test_targets = scheme.dig("test", "targets") if scheme.is_a?(Hash)
    if scheme.is_a?(Hash) && scheme["test"] && (!test_targets.is_a?(Array) || test_targets.empty?)
      errors << "scheme #{scheme_name}: test.targets must be a non-empty list when test is configured"
    end
  end
end

unless errors.empty?
  warn "XcodeGen spec preflight failed (root: #{root}):"
  warn "Parsed project.yml: #{spec_path}"
  errors.each { |e| warn " - #{e}" }
  exit 1
end

puts "XcodeGen spec preflight OK (root: #{root})"
puts "  YoujinMahjongAI info.path: #{targets['YoujinMahjongAI']['info']['path']}"
puts "  YoujinBroadcastExtension info.path: #{targets['YoujinBroadcastExtension']['info']['path']}"
puts "  #{targets.length} targets; source directories and plist files exist."
