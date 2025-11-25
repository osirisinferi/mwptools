#!/usr/bin/env ruby

# frequency of messages:
# e.g. mavreader /tmp/mav2u.bin | /tmp/mavfreq.rb

h =  {}
h.default = 0
n = 0
ARGF.each do |l|
  a = l.split
  if a.length > 7
    if a[3].match(/^mavlink_msg/)
      h[a[3]] += 1
      n += 1
    end
  end
end

h.sort_by {|k, v| v}.to_h.each do |_k,_v|
  pct = (_v*100.0/n)
  puts "%s %d %.2f%%" % [_k,_v,pct]
end
puts
puts "%s messages" % n
