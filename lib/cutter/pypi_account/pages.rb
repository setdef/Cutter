# frozen_string_literal: true

require_relative "account_page"
require_relative "project_page"

module Cutter
  module PyPIAccount
    class Pages
      def initialize(url, publisher)
        @url = url
        @publisher = publisher
      end

      def account(project) = AccountPage.new(@url, project, @publisher)

      def project(project) = ProjectPage.new(@url, project, @publisher)
    end
  end
end
