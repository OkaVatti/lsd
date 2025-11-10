require "option_parser"

module Lsd
  class OptionParser
    def self.parse(options : LsOptions)
      parser = ::OptionParser.new do |opts|
        opts.banner = "Usage: lsd [options] [directories...]"
        
        opts.on("-a", "--all", "Do not hide entries starting with .") do
          options.all = true
        end
        
        opts.on("-l", "--long", "Use a long listing format") do
          options.long = true
        end
        
        opts.on("-R", "--recursive", "List subdirectories recursively") do
          options.recursive = true
        end
        
        opts.on("-r", "--reverse", "Reverse order while sorting") do
          options.reverse = true
        end
        
        opts.on("-S", "--sort=size", "Sort by file size") do
          options.sort_by = :size
        end
        
        opts.on("-t", "--sort=time", "Sort by modification time") do
          options.sort_by = :time
        end
        
        opts.on("-h", "--help", "Show this help message") do
          puts opts
          exit
        end
        
        opts.on("-v", "--version", "Show version") do
          puts "lsd (Crystal) 1.0.0"
          exit
        end
      end
      
      parser.parse
    end
  end
end
