# frozen_string_literal: true

require "json"
require "webrick"
require "support/github_stand_in/exchange"

# A stand-in for GitHub's REST API: an HTTP server on a loopback address in
# the test's own process, which answers each request it was told to answer
# with a canned response, answers any other with 404, and records them all.
class GitHubStandIn
  # WEBrick's own handler for a block answers no PATCH, which GitHub's API
  # takes, so this one hands every method to the stand-in.
  class Servlet < WEBrick::HTTPServlet::AbstractServlet
    def initialize(server, stand_in)
      super
      @stand_in = stand_in
    end

    def service(request, response) = @stand_in.answer(request, response)
  end

  # Yields a stand-in while it answers.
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
    self
  end

  def stop
    @server.shutdown
    @thread.join
  end

  def url = "http://127.0.0.1:#{@server.config[:Port]}"

  # Answers `line`, a method and a path with its query, with `body` as JSON
  # and `status`.
  def on(line, body = {}, status = 200)
    @answers[line] = Answer.new(status, JSON.generate(body), {})
  end

  # Answers `line` with `bytes` as they are, as GitHub answers a request for
  # a file's raw content.
  def raw(line, bytes)
    @answers[line] = Answer.new(200, bytes, { "Content-Type" => "application/vnd.github.raw; charset=utf-8" })
  end

  # Answers `line` with `body` as one page of a list whose next page is at
  # `next_link`, a path of this stand-in or a whole URL, which may be at
  # another host.
  def paginate(line, body, next_link)
    link = URI.join(url, next_link)
    @answers[line] = Answer.new(200, JSON.generate(body), { "Link" => "<#{link}>; rel=\"next\"" })
  end

  # Makes `line`, which it must already answer, wait `seconds` before it
  # answers.
  def stall(line, seconds) = @answers[line] = @answers.fetch(line).with(delay: seconds)

  def answer(request, response)
    recorded = Request.from(request)
    @requests << recorded
    @answers.fetch(recorded.line, NOT_FOUND).write(response)
  end
end
