# frozen_string_literal: true

module Cutter
  module WinGet
    class Identifier
      # The publisher, the app, and up to six words more. It goes into the
      # path of a request, so Cutter takes fewer characters than WinGet does.
      FORM = /\A[A-Za-z0-9_+-]{1,32}(?:\.[A-Za-z0-9_+-]{1,32}){1,7}\z/

      def initialize(text)
        raise ArgumentError, "#{text.inspect} is no identifier of a WinGet package" unless FORM.match?(text)

        @text = text
      end

      def to_s = @text

      def publisher = words.fetch(0)

      def app = words.drop(1).join(" ")

      def folder = "manifests/#{@text[0].to_s.downcase}/#{words.join('/')}"

      def branch = "cutter/#{@text}"

      def file(kind) = "#{[@text, *kind].join('.')}.yaml"

      def placed(version, manifests) = manifests.transform_keys { "#{folder}/#{version}/#{it}" }

      private

      def words = @text.split(".")
    end
  end
end
