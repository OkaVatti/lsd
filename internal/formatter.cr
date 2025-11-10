module Lsd
  module Color
    RESET   = "\e[0m"
    BOLD    = "\e[1m"
    BLUE    = "\e[34m"
    CYAN    = "\e[36m"
    GREEN   = "\e[32m"
    MAGENTA = "\e[35m"
    YELLOW  = "\e[33m"
    RED     = "\e[31m"
  end

  class Formatter
    def initialize(options : Options)
      @options = options
    end

    def colorize(name : String, entry : FileEntry)
      return name unless @options.color

      if entry.symlink?
        "#{Color::CYAN}#{name}#{Color::RESET}"
      elsif entry.directory?
        "#{Color::BLUE}#{Color::BOLD}#{name}#{Color::RESET}"
      elsif entry.executable?
        "#{Color::GREEN}#{name}#{Color::RESET}"
      else
        ext = File.extname(name).downcase
        case ext
        when ".png", ".jpg", ".jpeg", ".gif", ".bmp"
          "#{Color::MAGENTA}#{name}#{Color::RESET}"
        when ".md", ".txt", ".markdown"
          "#{Color::YELLOW}#{name}#{Color::RESET}"
        when ".rb", ".cr", ".py", ".js", ".ts", ".go", ".rs"
          "#{Color::CYAN}#{name}#{Color::RESET}"
        else
          name
        end
      end
    end

    def human_size(bytes : Int64) : String
      return "0B" if bytes == 0
      units = ["B","K","M","G","T"]
      v = bytes.to_f
      u = 0
      while v >= 1024.0 && u < units.size - 1
        v /= 1024.0
        u += 1
      end
      sprintf("%.1f%s", v, units[u])
    end

    def format_long(entry : FileEntry)
      perms = entry.symlink? ? "l---------" : (entry.directory? ? "d---------" : "----------")
      nlink = 1
      uid = "user"
      gid = "group"
      size = "-"     # placeholder
      mtime = "---- -- --:--" # placeholder
      name = colorize(entry.name, entry)

      "%s %3d %5s %5s %8s %s %s" % [perms, nlink, uid, gid, size, mtime, name]
    end

    def format_simple(entries : Array(FileEntry))
      names = entries.map { |e| colorize(e.name, e) }
      col_count = 3
      widths = [] of Int32

      col_count.times do |i|
        col_items = names.each_with_index.select { |_, idx| idx % col_count == i }.map { |pair| pair.first }
        lengths = col_items.map { |s| strip_ansi(s).size }
        widths << (lengths.max || 0)
      end

      rows = ((names.size.to_f / col_count).ceil).to_i
      lines = Array(String).new

      rows.times do |r|
        line = String.build do |s|
          col_count.times do |c|
            idx = r + c * rows
            if idx < names.size
              item = names[idx]
              pad = widths[c] - strip_ansi(item).size
              pad = 0 if pad < 0
              s << item
              s << " " * (pad + 2)
            end
          end
        end
        lines << line.rstrip
      end

      lines.join("\n")
    end

    private def strip_ansi(s : String)
      s.gsub(/\e\[[0-9;]*m/, "")
    end
  end
end
