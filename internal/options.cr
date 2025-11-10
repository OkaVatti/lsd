module Lsd
  struct Options
    property long : Bool
    property all : Bool
    property recursive : Bool
    property reverse : Bool
    property human : Bool
    property sort_by : Symbol
    property color : Bool

    def initialize
      @long = false
      @all = false
      @recursive = false
      @reverse = false
      @human = false
      @sort_by = :name
      @color = true
    end
  end
end
