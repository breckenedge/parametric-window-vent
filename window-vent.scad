// Two-piece window vent, mm. Assembly +Y faces outdoors, +Z is up.
// Seat M4 hex nuts in the indoor recesses. Use M4 sealing washers outside.
// Cut closed-cell foam to the insulation template. Seal around the indoor bore
// and bolt holes, keeping the sloped outdoor sill clear for drainage.

part = "assembly"; // [assembly,print_layout,indoor_plate,outdoor_plate,insulation_template,section]
/* [Window plate] */
width = 150;
height = 170;
indoor_thickness = 3;
outdoor_thickness = 2.4;
corner_radius = 6;

/* [Insulated sandwich] */
// Finished thickness after tightening. Set to zero to omit insulation.
insulation_thickness = 6;
// Radial clearance for the cutout in the insulation.
cut_clearance = 0.5;
// Six M4 x 16 mm bolts with exterior sealing washers. Check length with foam compressed.
mount_hole_diameter = 4.5;
mount_inset = 8;

/* [Indoor captive nuts] */
// M4 hex nut, 7 mm across flats plus 0.2 mm clearance per side.
nut_pocket_width = 7.4;
nut_pocket_depth = 1.5;
/* [Hose connection] */
// Nominal hose size. The clamp surface uses the metric outside diameter.
spigot_od = 75; // [75:3 inch (75 mm),100:4 inch (100 mm)]
// Round section only. The last 5 mm hold the bead and lead-in.
spigot_length = 32;
tube_wall = 2.4;
// Radial rise near the tip. Set to zero for a straight slip fit.
bead = 0.6;

/* [Outdoor hood] */
// Extra space between the nominal tube diameter and each inside wall.
hood_margin = 2;
side_wall = 2;
blade_thickness = 2; // vertical thickness
// Minimum number of louver openings. The hood grows to clear the hose.
blade_count = 5; // [3:10]
pitch = 13;
drop = 19;
// Maximum +Y projection from the outdoor plate face (mm).
max_louver_depth = 22;
// Vertical thickness of roof and sill.
bond_width = 2.4;

/* [Hidden] */
$fn = 144;
eps = 0.05;
r = spigot_od / 2;
bore = r - tube_wall;
hood_width = spigot_od + 2*(hood_margin + side_wall);
depth = max_louver_depth;
openings = max(blade_count, ceil(spigot_od/pitch));
span = openings * pitch;
mouth_width = hood_width - 2*side_wall;
mouth_radius = min(6, mouth_width/4, span/4);
// Bound the largest inward shift at the rounded corners, with print margin.
corner_reach = norm([mouth_width/2-mouth_radius, span/2-mouth_radius]) + mouth_radius;
loft_height = ceil((corner_reach - bore) * 1.1);
top = span / 2;
bottom = -top;

assert(width > 2*corner_radius && height > 2*corner_radius && corner_radius > 0);
assert(indoor_thickness > 0 && outdoor_thickness > 0 && tube_wall > 0 && bore > 0);
assert(spigot_length >= 20 && bead >= 0 && bead <= 1.5);
assert(hood_width <= width && top + drop + bond_width <= height/2,
       "Hood exceeds plate. Reduce blade count or increase plate size.");
assert(hood_margin >= 0);
assert(blade_count == floor(blade_count) && blade_count >= 2);
assert(depth >= drop, "Keep drop at or below louver depth for a maximum 45 degree print overhang");
assert(drop > pitch && pitch > blade_thickness,
       "Blades must overlap vertically with an open air gap");
assert(side_wall > 0 && blade_thickness > 0 && bond_width >= blade_thickness);
stack = indoor_thickness + outdoor_thickness + insulation_thickness;
washer_radius = max(5,mount_hole_diameter);
assert(insulation_thickness >= 0 && cut_clearance >= 0);
assert(mount_hole_diameter > 0 && mount_inset >= max(corner_radius,washer_radius+1)
       && (width-hood_width)/2 >= mount_inset+washer_radius+1,
       "Leave room beside the hood for bolt heads and washers");
assert(mouth_width/2+cut_clearance < width/2-mount_inset-washer_radius
       && top+cut_clearance < height/2, "Insulation opening exceeds available space");

nut_radius = nut_pocket_width / (2*cos(30));
assert(nut_pocket_depth > 0 && nut_pocket_depth < indoor_thickness);
assert(nut_pocket_width > mount_hole_diameter && nut_radius < mount_inset);
assert(width/2-mount_inset > mouth_width/2+tube_wall+nut_radius, "Nut pocket touches loft");
module bolt_pattern() {
    for (i=[-1,1], j=[-1,0,1])
        translate([i*(width/2-mount_inset),j*(height/2-mount_inset)])
            children();
}

// Same hole pattern on both plates and the insulation cutting template.
module sheet_profile() {
    difference() {
        hull()
            for (i=[-1,1], j=[-1,1])
                translate([i*(width/2-corner_radius),j*(height/2-corner_radius)])
                    circle(r=corner_radius);
        children();
        bolt_pattern() circle(d=mount_hole_diameter);
    }
}

// Common opening for the slots, foam and adapter. Expand for clearance or wall.
module mouth(extra=0) {
    offset(r=mouth_radius+extra)
        square([mouth_width-2*mouth_radius,span-2*mouth_radius],center=true);
}

module insulation_template() {
    sheet_profile() mouth(cut_clearance);
}

// Loft between two thin sections. Extend the cutter through the plate and tube.
module transition(extra=0, cut=false) {
    base = cut ? indoor_thickness+eps : eps;
    hull() {
        translate([0,0,-base]) linear_extrude(base) mouth(extra);
        translate([0,0,loft_height-eps]) cylinder(h=eps,r=bore+extra);
    }
    if (cut)
        translate([0,0,loft_height-eps]) cylinder(h=spigot_length+2*eps,r=bore);
}

// Local Z points indoors. Print the hose adapter upright.
module indoor_plate() {
    L = spigot_length;
    difference() {
        union() {
            linear_extrude(indoor_thickness) sheet_profile();
            translate([0,0,indoor_thickness]) transition(tube_wall);
            translate([0,0,indoor_thickness+loft_height])
                rotate_extrude()
                    polygon([[0,-eps], [r,-eps], [r,L-5],
                             [r+bead,L-4], [r+bead,L-3],
                             [r-min(0.8,tube_wall/2),L], [0,L]]);
        }
        translate([0,0,indoor_thickness]) transition(cut=true);
        translate([0,0,indoor_thickness-nut_pocket_depth])
            bolt_pattern() cylinder(r=nut_radius,h=nut_pocket_depth+eps,$fn=6);
    }
}
// Each slot leaves a solid strip under the full length of the next blade.
// The back of every strip is flush with the insulation face at bed level.
module outdoor_slots() {
    for (i=[0:openings-1]) {
        upper = top - i*pitch - (i == 0 ? 0 : blade_thickness/2);
        lower = top - (i+1)*pitch + (i == openings-1 ? 0 : blade_thickness/2);
        translate([0,(upper+lower)/2])
            square([hood_width-2*side_wall,upper-lower],center=true);
    }
}

// Taper the wet upper face over the last 3 mm to form a narrow drip edge.
// The underside keeps its constant printable slope all the way to the tip.
module blade_profile(thickness) {
    start = depth - min(3, depth/2);
    tip = min(1.2, thickness);
    polygon([[0,0], [depth,-drop], [depth,tip-drop],
             [start,thickness-drop*start/depth], [0,thickness]]);
}

// The 2D profile uses [outward distance, height].
// All blades span the full width and fuse into both end walls.
module hood() {
    translate([-depth/2,0,0]) {
        linear_extrude(hood_width) {
            // Roof and sill slope down toward the screen.
            for (z=[top,bottom-bond_width])
                translate([0,z]) blade_profile(bond_width);
            for (i=[1:openings-1])
                translate([0,top-i*pitch-blade_thickness/2])
                    blade_profile(blade_thickness);
        }
        // Stop at the roof underside so its taper defines both top corners.
        for (z=[0,hood_width-side_wall])
            translate([0,0,z]) linear_extrude(side_wall)
                polygon([[0,bottom-bond_width],[depth,bottom-drop-bond_width],
                         [depth,top-drop],[0,top]]);
    }
}

// The outdoor plate's screen-facing surface stays at Y=0. The insulation
// and both plates extend indoors, leaving the full screen gap available.
module outdoor_assembly() {
    rotate([90,0,0]) linear_extrude(outdoor_thickness)
        sheet_profile() intersection() {
            mouth();
            outdoor_slots();
        }
    translate([-hood_width/2,depth/2,0]) rotate([90,0,90]) hood();
}

// Print both insulation faces down without supports. All blades, including
// the roof and sill, advance by at most one layer height per layer.
module outdoor_plate() {
    translate([0,0,outdoor_thickness])
        rotate([0,0,180]) rotate([90,0,0]) outdoor_assembly();
}

module print_layout() {
    gap = 8;
    translate([-(width+gap)/2,0,0]) indoor_plate();
    translate([(width+gap)/2,0,0]) outdoor_plate();
}
module assembly() {
    color("LightSteelBlue") outdoor_assembly();
    if (insulation_thickness > 0)
        color("Wheat") translate([0,-outdoor_thickness,0]) rotate([90,0,0])
            linear_extrude(insulation_thickness) insulation_template();
    color("Gainsboro") translate([0,indoor_thickness-stack,0])
        rotate([90,0,0]) indoor_plate();
}

if (part == "indoor_plate" || part == "plate") indoor_plate();
else if (part == "outdoor_plate" || part == "hood") outdoor_plate();
else if (part == "print_layout") print_layout();
else if (part == "insulation_template") insulation_template();
else if (part == "assembly") assembly();
else if (part == "section")
    intersection() {
        assembly();
        translate([0,-loft_height-spigot_length-stack-1,-height/2-1])
            cube([width,loft_height+spigot_length+stack+depth+2,height+2]);
    }
else assert(false, "Unknown part");
