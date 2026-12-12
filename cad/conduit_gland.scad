// =====================================================================
//  remote_condo_gate - BULKHEAD GLAND for the corrugated conduit (OD 10.5)
//  into a junction box (or any wall up to ~6 mm thick).
//  Outside: conduit socket (same as the boxes: snap rings + stop) and a
//  hex flange with a groove for the 1.5 mm silicone cord.
//  Inside: threaded shank + hex nut. Box hole: hole_d.
//  variant = "junction" (hole 18.5-19 mm) or "inner_box" (existing 16.3 mm hole).
//  Thread: printed round-profile thread (pitch 2.5), no library needed.
//  Conduit side sealed with 3:1 adhesive-lined heat-shrink.
//  Parametric - OpenSCAD 2021+
//
//  part = "body" | "nut" | "assembly"
//  Print: ASA, 4+ walls, 0.16 mm layers. Both parts are exported ready:
//  body standing on the conduit end (flange groove facing up), nut flat.
// =====================================================================

part = "assembly";
variant = "junction";     // "junction": junction box, hole 18.5-19 mm, walls up to ~7 mm
                          // "inner_box": existing 16.3 mm hole on the inner box (3 mm wall)
iv = variant == "inner_box";

// conduit socket (same values as the boxes)
tube_od   = 10.5;
tube_p    = 2.5;
sock_bore = tube_od + 0.4;
sock_wall = 1.6;
sock_len  = 14;           // insertion depth
snap_n    = 2;
snap_d    = tube_od - 0.8;
pass_d    = 8;            // wire passage through the stop and the shank

// flange + seal
fl_af  = iv ? 23 : 26;    // flange: hex across flats, or diameter of the round flange (inner_box)
fl_round = iv;            // inner_box: round flange, clears the lid skirt above the hole
fl_t   = 4;               // flange thickness
gr_r   = iv ? 9.9 : 11;   // groove centre radius (cord ring ~62 / ~69 mm long)
gr_w   = 2.0;  gr_d = 1.15;   // same groove as the boxes: 1.5 mm cord, ~23% compression

// thread (round profile made by twisting an offset circle)
th_D   = iv ? 15.8 : 18;   // major diameter
th_p   = iv ? 2.0 : 2.5;   // pitch
th_e   = iv ? 0.5 : 0.6;   // offset: thread depth = 2*th_e
th_clr = 0.3;             // radial play in the nut
sh_len = iv ? 7 : 14;     // shank length: wall + nut (inner_box: 3 mm wall + 4 mm nut, tip 3 mm from the PSU fuse)
hole_d = th_D + 0.5;      // hole to drill/cut in the box (18.5-19 mm)

// nut
nut_af = iv ? 21 : 24;
nut_h  = iv ? 4 : 6;      // inner_box: thin nut, the PSU fuse is 7 mm from the inner wall face
nut_ch = iv ? 0.8 : 1.5;  // thread lead-in chamfer on each nut face

// print aid: thin disc on the bed under the conduit end of the body (the body stands
// on a 1.6 mm ring otherwise). Remove after printing: cut the disc away around the
// socket and open the centre with a cutter or an 11 mm drill bit.
print_pad = true;
pad_d     = 34;
pad_t     = 0.6;

$fn = 96;

r_b  = sock_bore / 2;
r_o  = r_b + sock_wall;
r_sn = snap_d / 2;
r_p  = pass_d / 2;
ch   = r_b - r_p;                        // 45 degree cone at the bottom of the bore
z_b0 = fl_t + 1;                         // bottom of the cone (above the flange)
z_top = z_b0 + ch + sock_len;            // conduit end of the socket
rc   = th_D/2 - th_e;                    // thread circle radius

module hex(af, h) cylinder(d = af / cos(30), h = h, $fn = 6);

// round thread: circle offset by e, twisted one turn per pitch
module thread_solid(r, h) {
  linear_extrude(height = h, twist = -360 * h / th_p, slices = ceil(h / 0.2), convexity = 6)
    translate([th_e, 0]) circle(r = r, $fn = 64);
}

module body() {
  difference() {
    union() {
      // flange (wall face at z = 0)
      if (fl_round) cylinder(d = fl_af, h = fl_t); else hex(fl_af, fl_t);
      // socket, with a 45 degree transition from the flange (printable upside down)
      hull() {
        translate([0, 0, fl_t - 0.01]) cylinder(r = fl_af/2, h = 0.01);
        translate([0, 0, fl_t + 6]) cylinder(r = r_o, h = 0.01);
      }
      cylinder(r = r_o, h = z_top);
      // threaded shank, chamfered tip
      translate([0, 0, -sh_len]) intersection() {
        thread_solid(rc, sh_len + 0.01);
        cylinder(r1 = th_D/2 - 1, r2 = th_D/2 + 1 + sh_len, h = sh_len + 0.01);
      }
    }
    // wire passage
    translate([0, 0, -sh_len - 1]) cylinder(r = r_p, h = sh_len + z_top + 2);
    // conduit bore with 45 degree stop and lead-in chamfer
    rotate_extrude() polygon([[r_p - 0.01, z_b0], [r_b, z_b0 + ch], [r_b, z_top - 0.6],
                              [r_b + 0.6, z_top + 0.01], [r_p - 0.01, z_top + 0.01]]);
    // cord groove on the wall face
    translate([0, 0, -0.01]) difference() {
      cylinder(r = gr_r + gr_w/2, h = gr_d + 0.01);
      cylinder(r = gr_r - gr_w/2, h = gr_d + 1);
    }
  }
  // snap rings (symmetric 45 degree ridges, counted from the conduit end)
  for (i = [1 : snap_n]) if (snap_n > 0) let(z = z_top - i*tube_p*2)
    rotate_extrude() polygon([[r_b + 0.1, z - (r_b - r_sn)], [r_sn, z], [r_b + 0.1, z + (r_b - r_sn)]]);
}

module nut() {
  difference() {
    intersection() {
      hex(nut_af, nut_h);
      // chamfered hex corners, both faces
      cylinder(r1 = nut_af/2 + 0.3, r2 = nut_af/2 + 0.3 + nut_h, h = nut_h);
      cylinder(r1 = nut_af/2 + 0.3 + nut_h, r2 = nut_af/2 + 0.3, h = nut_h);
    }
    translate([0, 0, -0.01]) thread_solid(rc + th_clr, nut_h + 0.02);
    // lead-in chamfers
    translate([0, 0, -0.01]) cylinder(r1 = th_D/2 + 0.3, r2 = rc - th_e, h = nut_ch);
    translate([0, 0, nut_h - nut_ch + 0.01]) cylinder(r1 = rc - th_e, r2 = th_D/2 + 0.3, h = nut_ch);
  }
}

if (part == "body") {                                // conduit end on the bed
  translate([0, 0, z_top]) rotate([180, 0, 0]) body();
  if (print_pad) cylinder(d = pad_d, h = pad_t);
}
else if (part == "nut")  nut();
else {
  // preview: wall section 3 mm, nut inside
  body();
  color("lightgray", 0.4) translate([0, 0, -3]) difference() {
    translate([-20, -20, 0]) cube([40, 40, 3]);
    translate([0, 0, -1]) cylinder(d = hole_d, h = 5);
  }
  color("orange") translate([0, 0, -3 - nut_h]) nut();
  color("gray", 0.5) translate([0, 0, z_b0 + ch]) cylinder(d = tube_od, h = sock_len + 20);
}

echo(str("Gland (", variant, "): hole ", hole_d, " mm, flange ", fl_af, ", nut hex ", nut_af,
         ", cord ring ", round(2*PI*gr_r), " mm, length ", z_top + sh_len, " mm"));
