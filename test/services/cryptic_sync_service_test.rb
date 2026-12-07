require "test_helper"

class CrypticSyncServiceTest < ActiveSupport::TestCase
  test "validates the catalog version using the version endpoint" do
    requested_urls = []
    service = CrypticSync::CrypticSyncService.new(source_url: "https://example.test/catalog.json")
    service.define_singleton_method(:fetch_data) do |url|
      requested_urls << url
      { "version" => "2026-12-07" }
    end

    assert service.send(:validate_version?, "2026-12-07")
    assert_equal [ CrypticSync::CrypticSyncService::VERSION_URL ], requested_urls
  end

  test "rejects a catalog version that differs from the version endpoint" do
    service = CrypticSync::CrypticSyncService.new(source_url: "https://example.test/catalog.json")
    service.define_singleton_method(:fetch_data) { |_url| { "version" => "2026-12-07" } }

    assert_not service.send(:validate_version?, "2026-12-06")
  end
end
