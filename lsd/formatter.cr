require "file"
require "time"

module Lsd
  class Formatter
    # Define permission constants based on POSIX mode flags
    # We use explicit bitmasks which are universally supported.
    OWNER_READ    = 0o400
    OWNER_WRITE   = 0o200
    OWNER_EXEC    = 0o100
    GROUP_READ    = 0o040
    GROUP_WRITE   = 0o020
    GROUP_EXEC    = 0o010
    OTHERS_READ   = 0o004
    OTHERS_WRITE  = 0o002
    OTHERS_EXEC   = 0o001
    
    def self.format_size(size : Int64) : String
      return size.to_s if size < 1024
      
      units = %w[B KiB MiB GiB TiB PiB]
      unit_index = 0
      value = size.to_f
      
      while value >= 1024 && unit_index < units.size - 1
        value /= 1024
        unit_index += 1
      end
      
      if value == value.to_i
        "#{value.to_i} #{units[unit_index]}"
      else
        "#{value.round(1)} #{units[unit_index]}"
      end
    end

    # The actual mode (permissions) is accessed via `file.mode`.
    def self.format_permissions(file : File::Info) : String
      # FIX: Access the file mode and convert to Int32 to allow bitwise operations.
      mode = file.mode.to_i 
      
      type_char = case file.type
      when :directory then 'd'
      when :symlink   then 'l'
      when :file      then '-'
      else            '?'
      end

      perms = ""
      # Owner permissions (rwx)
      perms += (mode & OWNER_READ) != 0 ? "r" : "-"
      perms += (mode & OWNER_WRITE) != 0 ? "w" : "-"
      perms += (mode & OWNER_EXEC) != 0 ? "x" : "-"

      # Group permissions (rwx)
      perms += (mode & GROUP_READ) != 0 ? "r" : "-"
      perms += (mode & GROUP_WRITE) != 0 ? "w" : "-"
      perms += (mode & GROUP_EXEC) != 0 ? "x" : "-"

      # Others permissions (rwx)
      perms += (mode & OTHERS_READ) != 0 ? "r" : "-"
      perms += (mode & OTHERS_WRITE) != 0 ? "w" : "-"
      perms += (mode & OTHERS_EXEC) != 0 ? "x" : "-"
      
      # Note: This logic currently ignores setuid/setgid/sticky bits for simplicity.
      
      "#{type_char}#{perms}"
    end

    def self.format_time(time : Time) : String
      now = Time.now
      if time.year == now.year
        time.strftime("%b %d %H:%M")
      else
        time.strftime("%b %d %Y")
      end
    end

    def self.format_name(name : String, is_dir : Bool) : String
      if is_dir
        name + "/"
      else
        name
      end
    end
  end
end