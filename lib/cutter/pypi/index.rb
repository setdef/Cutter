# frozen_string_literal: true

require "json"
require "net/http"
require_relative "../site"
require_relative "answer"

module Cutter
  module PyPI
    class Index
      TIMEOUTS = { open_timeout: 10, read_timeout: 60, write_timeout: 60 }.freeze
      # PyPI's list of a project's files, as JSON.
      FILES = "application/vnd.pypi.simple.v1+json"
      MINT = "_/oidc/mint-token"

      def initialize(url, log, timeouts: TIMEOUTS)
        @site = Site.new(url, log, timeouts)
      end

      def files(project)
        answer = ask(Net::HTTP::Get.new(@site.link("simple/#{project}/"), "Accept" => FILES))
        return if answer.missing?

        answer.object.fetch("files").to_h { [it.fetch("filename"), it.dig("hashes", "sha256")] }
      end

      def token(id_token)
        request = Net::HTTP::Post.new(@site.link(MINT), "Content-Type" => "application/json")
        request.body = JSON.generate(token: id_token)
        answer = ask(request)
        String.try_convert(answer.object["token"]) || raise(answer.refusal)
      end

      private

      def ask(request) = Answer.new(request, @site.answer(request))
    end
  end
end
