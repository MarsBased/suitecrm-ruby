# frozen_string_literal: true

require "spec_helper"

describe SuiteCRM::Module do
  describe ".list" do
    it "sends the filter as the JSON body of the GET request" do
      url = "#{ENV.fetch('API_URL')}/module/Contacts"
      filter = { filter: { ubiquo_id_c: { eq: "42" } } }
      stub_request(:get, url).with(body: filter.to_json).to_return(body: { data: [{ id: "1" }] }.to_json)

      expect(described_class.list("Contacts", filter)).to eq("data" => [{ "id" => "1" }])
    end
  end
end
