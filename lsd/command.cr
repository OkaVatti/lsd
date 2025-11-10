require "file"
require "./formatter"
require "./file_utils"
require "./options"
require "./option_parser"

module Lsd
  class LsCommand
    def initialize
      @options = LsOptions.new
    end

    def run
      parse_options
      @options.directories.each do |dir|
        if File.directory?(dir)
          list_directory(dir)
        else
          puts "lsd: #{dir}: No such file or directory"
        end
      end
    end

    private def parse_options
      OptionParser.parse(@options)
      @options.directories = ARGV.empty? ? ["."] : ARGV
    end

    private def list_directory(path : String)
      files = [] of {String, File::Info}
      
      # FIX: Changed Dir.each_entry to Dir.each_child, which is the correct Crystal method
      Dir.each_child(path) do |entry|
        next if !@options.all && entry.starts_with?(".")
        
        full_path = File.join(path, entry)
        
        # Use try/catch or rescue block to gracefully handle files we can't read info for (e.g., broken symlinks)
        info = begin
          FileUtils.get_file_info(full_path)
        rescue ex
          # Print a warning but continue processing
          STDERR.puts "Warning: Could not get file info for #{full_path}: #{ex.message}"
          nil
        end
        
        if info
          files << {entry, info}
        end
      end
      
      # Sort files
      case @options.sort_by
      when :size
        files.sort_by! { |name, info| info.size }
      when :time
        # FIX: Changed info.mtime to info.modification_time
        files.sort_by! { |name, info| info.modification_time }
      else
        files.sort_by! { |name, info| name }
      end
      
      if @options.reverse
        files.reverse!
      end
      
      if @options.long
        print_long_format(files, path)
      else
        print_simple_format(files)
      end
      
      if @options.recursive
        # Need a puts here to separate the directories clearly
        files.select { |name, info| info.type == :directory }.each do |name, info|
          full_dir_path = File.join(path, name)
          puts "\n#{full_dir_path}:"
          list_directory(full_dir_path)
        end
      end
    end

    private def print_simple_format(files : Array({String, File::Info}))
      files.each do |name, info|
        puts Formatter.format_name(name, info.type == :directory)
      end
    end

    private def print_long_format(files : Array({String, File::Info}), path : String)
      max_size_width = files.map { |name, info| Formatter.format_size(info.size).size }.max || 0
      
      files.each do |name, info|
        # FIX: Changed info.mtime to info.modification_time for printing
        puts "#{Formatter.format_permissions(info)} #{Formatter.format_size(info.size).rjust(max_size_width)} #{Formatter.format_time(info.modification_time)} #{Formatter.format_name(name, info.type == :directory)}"
      end
    end
  end
end