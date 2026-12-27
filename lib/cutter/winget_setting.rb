# frozen_string_literal: true

require_relative "form_rule"
require_relative "mapping_rule"
require_relative "winget/identifier"

module Cutter
  module WinGetSetting
    IDENTIFIER = FormRule.new(WinGet::Identifier::FORM, "is not an identifier such as Acme.Invoice, of two to eight " \
                                                        "words with a period between")
    # The names that GitHub gives an account.
    ACCOUNT = FormRule.new(/\A[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}\z/,
                           "is not the name of a GitHub account")

    PROJECT = MappingRule.new({ "package" => IDENTIFIER, "account" => ACCOUNT },
                              stranger: "is not a setting of WinGet's", required: %w[account])
    PACKAGE = MappingRule.new({ "package" => IDENTIFIER },
                              stranger: "is not a key of a package's winget", required: %w[package])
  end
end
