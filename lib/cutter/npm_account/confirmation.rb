# frozen_string_literal: true

require "net/http"
require "stringio"
require_relative "../command_line/prompt"
require_relative "../npm/answer"
require_relative "../npm/refusal"
require_relative "../patience"
require_relative "../site"

module Cutter
  module NpmAccount
    class Confirmation
      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze
      # How often, and how long apart in seconds, Cutter asks npm whether the
      # person has confirmed: for 10 minutes.
      LOOKS = 300
      PAUSE = 2
      SKIP = "Choose there to skip it for the next 5 minutes, or npm asks again for each request."
      LATE = "nobody confirmed at npm within 10 minutes; run this again"

      def initialize(url, console, patience: Patience.new(LOOKS, PAUSE))
        @console = console
        @patience = patience
        # Each look would be a line of its own in the log.
        @site = Site.new(url, StringIO.new, TIMEOUTS)
        @late = false
      end

      def code(reply)
        link = reply.link
        return typed if link.empty?
        # Nobody is there to confirm for the next package either.
        raise Npm::Refusal, LATE if @late

        @console.err.puts("Confirm with your second factor: #{link}", SKIP,
                          "Cutter: GET #{@site.link('-/v1/done')}, until you have confirmed")
        awaited(Net::HTTP::Get.new(@site.own(reply.result)))
      end

      private

      def typed = CommandLine::Prompt.new(@console).line("npm asks for a code of your authenticator app: ").strip

      def awaited(request)
        answer = @patience.seek { confirmed(request) }
        return Npm::Answer.new(request, answer).token.to_s if answer

        @late = true
        raise Npm::Refusal, LATE
      end

      def confirmed(request)
        # npm answers 202 for as long as nobody has confirmed.
        @site.answer(request).then { |answer| answer unless answer.is_a?(Net::HTTPAccepted) }
      end
    end
  end
end
