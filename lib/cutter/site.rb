# frozen_string_literal: true

require "uri"
require_relative "github/error"
require_relative "github/exchange"
require_relative "github/origin"

module Cutter
  class Site
    def self.asked(request) = "#{request.method} #{request.path}"

    def initialize(url, log, timeouts)
      @base = URI("#{url.chomp('/')}/")
      @log = log
      @timeouts = timeouts
    end

    def host = @base.host.to_s

    def link(path) = URI.join(@base, path)

    def own(address)
      # An answer may give the address of the next request, which goes to no
      # other site.
      link = URI(address)
      return link if GitHub::Origin.new(link) == GitHub::Origin.new(@base)

      raise GitHub::Error, "#{@base} gave an address of another site, #{GitHub::Origin.new(link)}"
    end

    def answer(request)
      request["User-Agent"] = "Cutter"
      GitHub::Exchange.new(request, @timeouts, @log).answer
    end
  end
end
