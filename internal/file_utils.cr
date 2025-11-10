module Lsd
  class FileEntry
    getter path : String
    getter name : String

    def initialize(path : String)
      @path = path
      @name = File.basename(path)
    end

    def exists?
      File.exists?(@path)
    end

    def directory?
      File.directory?(@path)
    end

    def symlink?
      File.symlink?(@path)
    end

    # Use deprecated method; works for now
    def executable?
      File::Info.executable?(@path)
    end
  end
end
