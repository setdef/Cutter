# frozen_string_literal: true

class ExamplePage
  def initialize(root, name)
    @root = root
    @name = name
    @real = File.realpath(File.join(root, name))
  end

  def readable?
    # A link to a file outside README.md and docs/ would write there, so such a
    # page is left as it is, and so is a folder.
    File.file?(@real) && (@real == File.join(@root, "README.md") || @real.start_with?("#{File.join(@root, 'docs')}/"))
  end

  def raise_to(release)
    text = File.binread(@real)
    raised = release.raise_in(text)
    return if raised == text

    File.binwrite(@real, raised)
    @name
  end
end
