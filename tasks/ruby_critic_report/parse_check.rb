# frozen_string_literal: true

require "prism"

class RubyCriticReport
  class ParseCheck
    def initialize(path)
      @path = path
      @refusals = []
      # RubyCritic reads each file's methods and modules from this parser's
      # syntax tree. It rescues the parser's refusal and reads a file it can't
      # parse as one with no methods, so nothing else reports the refusal. The
      # parser hands each refusal to its consumer, which here keeps it instead
      # of printing it to standard error.
      @parser = Prism::Translation::ParserCurrent.default_parser
      @parser.diagnostics.consumer = @refusals.method(:push)
    end

    def problems
      @parser.parse(Parser::Source::Buffer.new(@path, source: File.read(@path)))
      []
    rescue Parser::SyntaxError
      @refusals.map { "#{@path}:#{it.location.line}: RubyCritic can't parse this file: #{it.message}" }
    end
  end
end
