# frozen_string_literal: true

require "json"

class GitHubStandIn
  # One request the stand-in received.
  Request = Data.define(:verb, :path, :headers, :body) do
    def self.from(request)
      new(request.request_method, request.unparsed_uri, request.header.transform_values(&:first), request.body)
    end

    def self.credentials(requests, path)
      # Who asked for what is below `path`, each once.
      requests.select { it.path.start_with?(path) }.map { it.headers["authorization"] }.uniq
    end

    def line = "#{verb} #{path}"

    def json = JSON.parse(body)
  end

  # One canned answer the stand-in gives, after it waits `delay` seconds.
  Answer = Data.define(:status, :body, :headers, :delay) do
    def initialize(status:, body:, headers:, delay: 0) = super

    def write(response)
      sleep delay
      response.status = status
      response.body = body
      headers.each { |name, value| response[name] = value }
    end
  end

  NOT_FOUND = Answer.new(404, JSON.generate(message: "Not Found"), {})
end
