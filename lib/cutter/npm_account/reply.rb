# frozen_string_literal: true

require "json"
require_relative "reason"

module Cutter
  module NpmAccount
    class Reply
      # npm writes a JSON object for each thing it says, one after another.
      EACH = /^\{.*?^\}/m

      def initialize(out, err, done)
        @documents = out.scan(EACH).map { JSON.parse(it.to_s) }
        @err = err
        @done = done
      end

      # @dynamic documents
      attr_reader :documents

      def done? = @done

      def missing? = code == "E404"

      def code = error["code"].to_s

      def link = error["authUrl"].to_s

      def result = error["doneUrl"].to_s

      def problem = @done ? nil : Reason.new(error["summary"].to_s, @err).to_s

      private

      def error = @documents.last.to_h["error"].to_h
    end
  end
end
