#!/bin/bash

# Run ERVmap2.rb Ruby script. Creat a log file recording the console messages.
ruby ERVmap2.rb 2>&1 | tee -a /Volumes/ORANGE/ERVmap2_data/ERVmap2.log

