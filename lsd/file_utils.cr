require "file"

module Lsd
  class FileUtils
    def self.get_file_info(path : String) : File::Info?
      begin
        File.info(path)
      rescue File::NotFoundError
        nil
      end
    end
  end
end
