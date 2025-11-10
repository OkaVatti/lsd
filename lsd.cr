#!/usr/bin/env crystal

require "./lsd/*"

# Run the command
Lsd::LsCommand.new.run
