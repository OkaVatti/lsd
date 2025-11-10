module Lsd
  class Command
    def self.run(argv : Array(String))
      parsed = OptionParser.parse(argv)
      options = parsed[:options]
      paths = parsed[:paths]

      formatter = Formatter.new(options)

      multiple = paths.size > 1
      first_out = true

      visited = Set(String).new

      i = 0
      while i < paths.size
        path = paths[i]

        if multiple
          puts "#{path}:"
        elsif !first_out
          puts
        end

        begin
          list_path(path, options, formatter, visited)
        rescue ex : Exception
          STDERR.puts "lsd: #{path}: #{ex.message}"
        end

        first_out = false
        i += 1
      end
    end

    private def self.list_path(path : String, options : Options, formatter : Formatter, visited : Set(String))
      if File.exists?(path)
        if File.directory?(path)
          list_directory(path, options, formatter, visited)
        else
          e = FileEntry.new(path)
          if options.long
            puts formatter.format_long(e)
          else
            puts formatter.format_simple([e])
          end
        end
      else
        STDERR.puts "lsd: cannot access '#{path}': No such file or directory"
      end
    end

    def self.list_directory(dir_path : String, options : Options, formatter : Formatter, visited : Set(String))
      real = safe_realpath(dir_path)

      if visited.includes?(real)
        STDERR.puts "lsd: skipping recursive visit of '#{dir_path}' (already visited)"
        return
      end

      visited.add(real)

      begin
        entries = Dir.entries(dir_path).map { |n| File.join(dir_path, n) }
      rescue ex : Exception
        STDERR.puts "lsd: cannot open directory '#{dir_path}': #{ex.message}"
        return
      end

      entries = entries.select do |p|
        bn = File.basename(p)
        next true if options.all
        !bn.starts_with?(".")
      end

      file_entries = entries.map { |p| FileEntry.new(p) }
      file_entries = sort_entries(file_entries, options)

      if options.long
        file_entries.each do |e|
          puts formatter.format_long(e)
        end
      else
        puts formatter.format_simple(file_entries)
      end

      if options.recursive
        file_entries.each do |e|
          next unless e.directory?
          next if [".", ".."].includes?(e.name)

          puts
          puts "#{e.path}:"

          begin
            sub_real = safe_realpath(e.path)
            if visited.includes?(sub_real)
              STDERR.puts "lsd: skipping recursive visit of '#{e.path}' (already visited)"
              next
            end
          rescue
          end

          list_directory(e.path, options, formatter, visited)
        end
      end
    end

    def self.safe_realpath(path : String) : String
      begin
        File.realpath(path)
      rescue
        File.expand_path(path)
      end
    end

    def self.sort_entries(entries : Array(FileEntry), options : Options) : Array(FileEntry)
      sorted = entries.sort_by { |e| e.name.downcase }
      options.reverse ? sorted.reverse! : sorted
      sorted
    end
  end
end
