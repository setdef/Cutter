# frozen_string_literal: true

require "test_helper"
require "cutter/npm/batch"

class NpmBatchTest < Minitest::Test
  Package = Data.define(:name, :needs)
  ORDER = lambda do |needs|
    Cutter::Npm::Batch.new(needs.map { |name, others| Package.new(name, others) }).ordered.map(&:name)
  end

  def test_puts_each_package_after_those_it_needs
    assert_equal %w[c b a], ORDER.call({ "a" => ["b"], "b" => ["c"], "c" => [] })
  end

  def test_keeps_packages_that_need_each_other
    assert_equal %w[c a b], ORDER.call({ "a" => ["b"], "b" => ["a"], "c" => ["elsewhere"] })
  end
end
