require "karafka/web"

Rails.application.config.to_prepare do
  Karafka::Web.setup do |config|
  end

  unless File.basename($0) == "rake" || ARGV.include?("db:migrate")
    Karafka::Web.enable!
  end
end
