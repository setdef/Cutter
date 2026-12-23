# frozen_string_literal: true

module Cutter
  class BranchFile
    def initialize(checkout, path)
      @checkout = checkout
      @path = path
    end

    def read = @checkout.read(@path)

    def write(text) = @checkout.write(@path, text)

    def rewrite = write(yield(read.to_s))

    def branch = @checkout.branch

    def commit = @checkout.tip

    def to_s = "#{@path} at #{commit[0, 7]} on #{branch}"
  end
end
