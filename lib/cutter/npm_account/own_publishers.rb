# frozen_string_literal: true

require_relative "../npm/trusted"

module Cutter
  module NpmAccount
    class OwnPublishers
      UNSEEN = "npm took the setup, and doesn't list it"

      def initialize(reply, claims)
        @problem = reply.problem
        @publishers = reply.documents.map { Npm::Trusted.new(it) }.select { it.for?(claims) }
      end

      # @dynamic problem
      attr_reader :problem

      def ids = @publishers.map(&:id)

      def kept?(used) = @publishers.any? { it.kept_by?(used) }

      def fault = @problem || (UNSEEN if @publishers.none?(&:publishes?))
    end
  end
end
