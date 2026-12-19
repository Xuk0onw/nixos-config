select(.is_dark_mode == true) | .base16 as $p |
def color($key):
  $p["base" + $key] | if test("^#[0-9a-fA-F]{6}$") then . else error("invalid palette") end;
def setting($name; $key): "theme[\($name)]=\"\(color($key))\"";

({
  main_bg:"00", main_fg:"05", title:"0D", hi_fg:"0E",
  selected_bg:"0D", selected_fg:"00", inactive_fg:"03", graph_text:"04",
  meter_bg:"02", proc_misc:"0A", div_line:"03",
  cpu_box:"0D", mem_box:"0B", net_box:"0C", proc_box:"0E"
} | to_entries[] | setting(.key; .value)),
({
  temp:["0B","0A","08"], cpu:["0D","0E","08"], free:["0C","0D","0B"],
  cached:["0C","0D","0E"], available:["0B","0C","0D"], used:["0D","09","08"],
  download:["0D","0C","0B"], upload:["0E","0A","09"], process:["0C","0D","0E"]
} | to_entries[] |
  setting(.key + "_start"; .value[0]),
  setting(.key + "_mid"; .value[1]),
  setting(.key + "_end"; .value[2]))
