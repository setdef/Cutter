# frozen_string_literal: true

require_relative "setting_rules"

module Cutter
  class FormRule
    def initialize(form, words)
      @form = form
      @words = words
    end

    def call(value, path) = SettingRules.string(value, path) || (path.problem(@words) unless @form.match?(value))
  end
end
