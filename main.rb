require_relative "url"
require_relative "browser"

# Usage: bundle exec ruby main.rb http://example.org/
abort "usage: ruby main.rb URL" if ARGV.empty?

browser = Browser.new(title: "Browser.rb")
browser.load(url: URL.new(ARGV[0]))
Tk.mainloop
