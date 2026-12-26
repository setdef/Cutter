# frozen_string_literal: true

require "json"

class GitHubStandIn
  # One request the stand-in received.
  Request = Data.define(:verb, :path, :headers, :body) do
    def self.from(request)
      new(request.request_method, request.unparsed_uri, request.header.transform_values(&:first), request.body)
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

  FORBIDDEN = Answer.new(403, JSON.generate(message: "Resource not accessible by integration"), {})
  NOT_FOUND = Answer.new(404, JSON.generate(message: "Not Found"), {})
end
