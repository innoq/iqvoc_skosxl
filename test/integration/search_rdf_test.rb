require File.join(File.expand_path(File.dirname(__FILE__)), '../integration_test_helper')

class SearchRdfTest < ActionDispatch::IntegrationTest
  setup do
    Iqvoc::Xllabel.base_class.create!(value: 'Water', language: 'en', origin: 'rdf_water', published_at: Time.now)
  end

  test 'xl label search results are available as RDF' do
    { ttl: ['sdc:link :rdf_water', 'skosxl:literalForm "Water"@en'],
      nt: ['literalForm', '"Water"@en'],
      rdf: ['rdf_water', 'Water'] }.each do |format, expected|
      get search_path(lang: 'en', format: format, q: 'Water', t: 'xllabels', l: ['en'])

      assert_response :success, format.to_s
      expected.each { |text| assert_includes response.body, text, "#{format}: #{text}" }
    end
  end

  test 'blank search for xl labels as RDF' do
    get search_path(lang: 'en', format: 'ttl', q: '', t: 'xllabels', l: ['en'])

    assert_response :success
    assert_includes response.body, 'skosxl:literalForm "Water"@en'
  end
end
