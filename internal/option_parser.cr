# internal/option_parser.cr
module Lsd
  class OptionParser
    def self.parse(args : Array(String))
      options = Options.new
      paths = [] of String

      i = 0
      while i < args.size
        a = args[i]
        if a.starts_with?("-")
          if a == "--"
            (i + 1).upto(args.size - 1) { |j| paths << args[j] }
            break
          elsif a.starts_with?("--")
            case a
            when "--help"
              print_help
              exit 0
            when "--long"
              options.long = true
            when "--all"
              options.all = true
            when "--recursive"
              options.recursive = true
            when "--reverse"
              options.reverse = true
            when "--human-readable"
              options.human = true
            when "--no-color"
              options.color = false
            else
              # unknown long option - ignore for now
            end
          else
            a[1..-1].each_char do |ch|
              case ch
              when 'l' then options.long = true
              when 'a' then options.all = true
              when 'R' then options.recursive = true
              when 'r' then options.reverse = true
              when 'h' then options.human = true
              when 't' then options.sort_by = :time
              when 'S' then options.sort_by = :size
              else
                # ignore unknown short option
              end
            end
          end
        else
          paths << a
        end
        i += 1
      end

      paths << "." if paths.empty?
      { options: options, paths: paths }
    end

    def self.print_help
      puts "lsd — pretty ls clone (Crystal)"
      puts "Usage: lsd [options] [file ...]"
      puts "Options:"
      puts "  -l, --long            long listing"
      puts "  -a, --all             include hidden files"
      puts "  -R, --recursive       list directories recursively"
      puts "  -r, --reverse         reverse sort order"
      puts "  -h, --human-readable  human readable sizes"
      puts "  -t                    sort by modification time"
      puts "  -S                    sort by size"
      puts "      --no-color        disable color output"
      puts "      --help            show this help"
    end
  end
end
