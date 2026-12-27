# frozen_string_literal: true

require "uri"
require_relative "browser_answer"
require_relative "refusal"

module Cutter
  module CommandLine
    class SecurityKey
      # RubyGems.org's link lasts 2 minutes, and a look every 3 seconds stays
      # far below the 100 requests it takes in 10 minutes.
      EVERY = 3
      LOOKS = 40
      LATE = "RubyGems.org saw no security key in time; run it again"

      def initialize(account, err, nap: ->(seconds) { sleep(seconds) })
        @account = account
        @err = err
        @nap = nap
      end

      def code
        link = URI(@account.link)
        BrowserAnswer.open("#{link.scheme}://#{link.host}") do |port|
          @err.puts("Open #{link}?port=#{port} in your browser within 2 minutes, and use your security key there.",
                    "Cutter: asking RubyGems.org every #{EVERY} seconds whether you have")
          awaited(File.basename(link.path.to_s))
        end
      end

      private

      def awaited(token)
        looks = LOOKS.times.lazy.map { looked(token) }
        looks.find { !it.pending? }&.code || raise(Refusal, LATE)
      end

      def looked(token)
        @nap.call(EVERY)
        @account.linked(token)
      end
    end
  end
end
