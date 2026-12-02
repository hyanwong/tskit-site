require 'json'
require 'open-uri'
require 'open-uri/cached'

module Jekyll_Get_DOI
  class Generator < Jekyll::Generator
    safe true
    priority :highest

    MAX_ATTEMPTS = 5

    def fetch_doi(doi)
      attempt = 0
      begin
        attempt += 1
        JSON.load(URI("https://api.crossref.org/works/#{doi}").open())
      rescue OpenURI::HTTPError, SocketError, Timeout::Error => e
        if attempt < MAX_ATTEMPTS
          sleep(2**attempt)
          retry
        end
        Jekyll.logger.warn "DOI:", "Could not fetch #{doi}: #{e.message}"
        nil
      end
    end

    def generate(site)
      site.collections['resources'].docs.each do |p|
        if p.data['doi'] then
            doc = fetch_doi(p.data['doi'])
            next if doc.nil?
            source = doc["message"]
            p.data["title"] = source["title"]
            p.data["journal"] = source["container-title"]
            begin
                p.data["year"] = source["published-online"]["date-parts"][0][0]
            rescue
                p.data["year"] = source["published-print"]["date-parts"][0][0]
            end
            authors = source["author"].map {|x| x["family"]}
            p.data["author"] = authors[0]
            if authors.length > 1 then
                p.data["author"] = "#{authors[0]} <em>et al.</em>"
            end
            p.data["url"] = "https://doi.org/#{p.data['doi']}"
        end
      end
    end
  end
end
