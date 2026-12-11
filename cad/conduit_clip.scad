// =====================================================================
//  remote_condo_gate - snap-in wall CLIP for the corrugated conduit
//  (measured OD 10.5: standard 10/12 mm clips do not fit it well).
//  Parametric - OpenSCAD 2021+
//
//  mount = "screw": side tab with a countersunk hole (screw 3-3.5 mm + plug)
//  mount = "tape" : flat base without holes, for a strip of VHB / outdoor
//                   double-sided tape where you cannot drill
//
//  Exported already in print orientation: C profile flat on the bed, no supports,
//  ASA, 100% infill or 5+ walls: the ring then flexes along its layers.
// =====================================================================

mount   = "screw";      // "screw" | "tape"
n       = 1;            // clips per plate (spaced 5 mm), handy for a batch

tube_od = 10.5;         // conduit outer diameter (same value as the boxes)
fit     = 0.2;          // radial play: the conduit can still slide for thermal expansion
ring_t  = 1.8;          // ring thickness
open_w  = 0.8 * tube_od;// snap opening: ~80% of the diameter
w       = 10;           // clip width (along the conduit)
base_t  = 3;            // base thickness
tab_l   = 10;           // screw tab length (mount = "screw")
scr_d   = 3.6;          // screw hole
csk_d   = 7.2;          // countersink diameter (90 degrees)
tape_l  = 8;            // extra base length on each side (mount = "tape")

$fn = 96;

r_i = tube_od/2 + fit;
r_o = r_i + ring_t;
cy  = base_t + r_i;     // conduit axis height: the conduit rests on the base

bx0 = mount == "tape" ? -r_o - tape_l : -r_o;
bx1 = mount == "tape" ?  r_o + tape_l :  r_o + tab_l;
hx  = r_o + tab_l/2;    // screw hole position

module profile() {
  // light rounding of all edges (also the snap lips)
  offset(r=0.4) offset(delta=-0.4) difference() {
    union() {
      translate([bx0, 0]) square([bx1 - bx0, base_t]);
      translate([0, cy]) circle(r=r_o);   // its bottom sinks into the base: solid joint
    }
    translate([0, cy]) circle(r=r_i);
    // snap opening on top
    translate([-open_w/2, cy]) square([open_w, r_o + 1]);
  }
}

module clip() {
  difference() {
    linear_extrude(w) profile();
    if (mount == "screw") translate([hx, -0.01, w/2]) rotate([-90, 0, 0]) {
      cylinder(d=scr_d, h=base_t + 1, $fn=32);
      // countersink on the top face of the tab
      translate([0, 0, base_t - (csk_d - scr_d)/2 + 0.02]) cylinder(d1=scr_d, d2=csk_d, h=(csk_d - scr_d)/2, $fn=32);
    }
  }
}

for (i = [0 : n - 1]) translate([0, i * (cy + r_o + 5), 0]) clip();

echo(str("Clip: ", bx1 - bx0, " x ", w, " mm base, conduit axis ", cy, " mm from the wall"));
