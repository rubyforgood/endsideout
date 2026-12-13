require "test_helper"
require "axe-capybara"
require "axe/matchers/be_axe_clean"

# Chrome 158+ rejects the wildcard origin ("*") that Capybara 3.40.0 passes to
# Storage.clearDataForOrigin when resetting sessions, raising
# "invalid argument: * is not a valid URL" in teardown. Fall back to clearing
# the origin of the Capybara test server.
# TODO: Remove this patch once a Capybara release includes
# https://github.com/teamcapybara/capybara/pull/2868
module CapybaraChromeResetPatch
  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    server = Capybara.current_session.server
    super(cmd, **params, origin: "http://#{server.host}:#{server.port}")
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)

class ApplicationSystemTestCase< ActionDispatch::SystemTestCase
  if ENV["CAPYBARA_SERVER_PORT"]
    served_by host: "rails-app", port: ENV["CAPYBARA_SERVER_PORT"]

    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ], options: {
      browser: :remote,
      url: "http://#{ENV["SELENIUM_HOST"]}:4444"
    }
  else
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
  end

  def assert_accessible
    matcher = Axe::Matchers::BeAxeClean.new
    audit = matcher.audit(page)
    assert audit.passed?, audit.failure_message
  end
end
