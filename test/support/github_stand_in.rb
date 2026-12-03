# frozen_string_literal: true

require "json"
require "webrick"
require "support/github_stand_in/exchange"

class GitHubStandIn
  class Servlet < WEBrick::HTTPServlet::AbstractServlet
    def initialize(server, stand_in)
      super
      @stand_in = stand_in
    end

    def service(request, response)
      # WEBrick's own handler for a block answers no PATCH, which GitHub's API
      # takes, so every method goes to the stand-in.
      @stand_in.answer(request, response)
    end
  end

  def self.open
    stand_in = new.start
    begin
      yield stand_in
    ensure
      stand_in.stop
    end
  end

  attr_reader :requests

  def initialize
    @answers = {}
    @requests = []
    @server = WEBrick::HTTPServer.new(BindAddress: "127.0.0.1", Port: 0, Logger: WEBrick::Log.new(File::NULL),
                                      AccessLog: [])
    @server.mount("/", Servlet, self)
    @thread = nil
  end

  def start
    @thread = Thread.new { @server.start }
    # WEBrick ends a server that was shut down before it started only by
    # never returning from `start`, which `stop` then waits for.
    Thread.pass until @server.status == :Running
    self
  end

  def stop
    @server.shutdown
    @thread.join
  end

  def url = "http://127.0.0.1:#{@server.config[:Port]}"

  def on(line, body = {}, status = 200)
    @answers[line] = Answer.new(status, JSON.generate(body), {})
  end

  def limit(line, status, headers) = @answers[line] = Answer.new(status, JSON.generate({}), headers)

  def raw(line, bytes)
    @answers[line] = Answer.new(200, bytes, { "Content-Type" => "application/vnd.github.raw; charset=utf-8" })
  end

  def paginate(line, body, next_link)
    link = URI.join(url, next_link)
    @answers[line] = Answer.new(200, JSON.generate(body), { "Link" => "<#{link}>; rel=\"next\"" })
  end

  def stall(line, seconds) = @answers[line] = @answers.fetch(line).with(delay: seconds)

  def answer(request, response)
    recorded = Request.from(request)
    @requests << recorded
    line = recorded.line
    # A line that ends with `?` answers any query on its path, for a request
    # whose query a test can't know, such as one with the time it was made.
    @answers.fetch(line) { @answers.fetch(line.sub(/\?.*\z/, "?"), NOT_FOUND) }.write(response)
  end
end
