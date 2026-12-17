# Loads KEY=VALUE pairs from .env in development and test, so local secrets
# don't have to be exported in the shell. Variables already set in the
# environment win. Production should use real environment variables.
env_file = Rails.root.join(".env")

if (Rails.env.development? || Rails.env.test?) && env_file.exist?
  env_file.each_line do |line|
    line = line.strip
    next if line.empty? || line.start_with?("#")

    key, value = line.split("=", 2)
    next if key.nil? || value.nil?

    ENV[key.strip] ||= value.strip.delete_prefix('"').delete_suffix('"')
  end
end
