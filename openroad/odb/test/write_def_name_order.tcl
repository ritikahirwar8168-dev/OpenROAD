source "helpers.tcl"
source "helper.tcl"

lassign [createSimpleDB 1] db lib
set block [odb::dbBlock_create [$db getChip] top]
set master [$lib findMaster "and2"]

foreach suffix {_2 {} _10} {
  odb::dbInst_create $block $master "shared_prefix_component$suffix"
  set net [odb::dbNet_create $block "shared_prefix_net$suffix"]
  odb::dbBTerm_create $net "shared_prefix_pin$suffix"
}

set def_file [make_result_file "write_def_name_order.def"]
write_def $def_file
set stream [open $def_file r]
set names {}
while { [gets $stream line] >= 0 } {
  if { [regexp {^\s*-\s+(\S+)} $line -> name] } {
    lappend names $name
  }
}
close $stream

foreach prefix {shared_prefix_component shared_prefix_pin shared_prefix_net} {
  check "$prefix order" { lsearch -all -inline $names "$prefix*" } \
    [list $prefix ${prefix}_10 ${prefix}_2]
}
exit_summary
