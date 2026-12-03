# Capybara 3.40.0 uses Storage.clearDataForOrigin(origin: "*") when
# resetting Chrome sessions. Chrome 158 rejects that wildcard origin.
# Keep cookie and application-origin storage clearing intact during tests.
require "uri"

module Chromium158CapybaraResetCompatibility
  private

  def execute_cdp(command, params = {})
    return super unless command == "Storage.clearDataForOrigin" && params[:origin] == "*"

    storage_types = params.fetch(:storageTypes, "").split(",")
    super("Network.clearBrowserCookies") if storage_types.delete("cookies")
    return if storage_types.empty?

    server_url = Capybara.current_session.server&.base_url
    raise "Cannot clear browser storage without the Capybara application origin" if server_url.nil?

    uri = URI.parse(server_url)
    origin = "#{uri.scheme}://#{uri.host}:#{uri.port}"
    super(command, params.merge(origin:, storageTypes: storage_types.join(",")))
  end
end

if Gem.loaded_specs["capybara"]&.version == Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(Chromium158CapybaraResetCompatibility)
end
