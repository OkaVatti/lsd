module Lsd
  class LsOptions
    property all : Bool = false
    property long : Bool = false
    property recursive : Bool = false
    property reverse : Bool = false
    property sort_by : Symbol = :name
    property directories : Array(String) = [] of String
    
    def initialize
      @directories = [] of String
    end
  end
end
