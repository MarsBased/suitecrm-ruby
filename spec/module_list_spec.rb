# frozen_string_literal: true

require "spec_helper"

describe SuiteCRM::Module do
  describe ".list" do
    let(:url) { "#{ENV.fetch('API_URL')}/module/Contacts" }

    it "sends the filter and the page as a query string" do
      params = { filter: { operator: "and", ubiquo_id_c: { eq: "42" } }, page: { number: "1", size: "20" } }
      stub_request(:get, url).with(query: hash_including(
        "filter" => { "operator" => "and", "ubiquo_id_c" => { "eq" => "42" } },
        "page" => { "number" => "1", "size" => "20" }
      )).to_return(body: { data: [{ id: "1" }] }.to_json)

      expect(described_class.list("Contacts", params)).to eq("data" => [{ "id" => "1" }])
    end

    it "sends no body" do
      stub_request(:get, url).with(query: hash_including({})).to_return(body: { data: [] }.to_json)

      described_class.list("Contacts", filter: { name: { eq: "Acme" } })

      expect(a_request(:get, %r{module/Contacts}).with { |req| req.body.to_s.empty? }).to have_been_made
    end
  end
end
