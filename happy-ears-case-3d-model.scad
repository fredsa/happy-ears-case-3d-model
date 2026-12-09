//$fn=5;

delta=0.01;

cavity=[25,32,10]; //[15,32,10];
wall=2;
outside=cavity+2*[wall,wall,wall];
corner_r=2;

assist_gap=2.1 + .1; // house key =~ 2.1

rail_h=7;
rail_w=wall;
rail_engage_w=1;

wall_h_bottom=outside[2]-wall-rail_h;
wall_h_top=wall;

// Width of full height section.
wfh=wall;

// Width of parital height section.
wph=outside[0]-wfh;

// Material to remove for adjacent interlocking geometry.
overlapgap=.02;

bump_r=1;
bump_h=.5;
bump_w=1.5;
bump_inset_x=1;
bump_inset_l=3;

stop_l=6;
stop_w=1;
stop_fn=20;

module container(wall_h, top) {
    difference() {
        // Outside box.
        translate([1,1,1])
        minkowski() {
            $fn=20;
            cube(outside-[wall,wall,wall]);
            sphere(1);
        }

        // Create assist gap.
        translate([wall+cavity[0]-assist_gap+delta, rail_w+rail_engage_w+stop_l, -delta])
            cube([assist_gap+delta, cavity[1]-2*stop_l-2*rail_engage_w, wall+2*delta]);
        
        // Remove central cavity.
        translate([wall,wall,wall])
            cube(cavity);

        // Remove top portion of the box.
        translate([wfh,-delta,wall_h-rail_h+rail_h])
            cube(outside+[0,2*delta,2*delta]);

        if (top) {
            // Remove second top portion of the box.
            translate([wall-delta,-delta,wall_h+rail_h-rail_h-delta])
                cube([outside[0]-wall,outside[1]+2*delta,outside[2]+2*delta]);

            // Remove right portion of the box.
            translate([outside[0]-wfh,-delta,-delta])
                cube(outside+[0,2*delta,2*delta]);
        } else {
            // Remove front face.
            translate([outside[0]-wall-delta,0,0])
                cube([wall+delta,outside[1],outside[2]]);
        }
  }
}

module railseed(length) {
    translate([0,length,0])
    rotate([90, 0, 0])
    linear_extrude(length)
        //   __
        //  |  \
        //  |  /
        //  |  \
        //  |  /
        //  |  \
        //  |  /
        //  |  \
        //  +---
        polygon(points=[
            [0,0],
            [wall-overlapgap,0],
            [wall-1-overlapgap,1],
            [wall-overlapgap,2],
            [wall-1-overlapgap,3],
            [wall-overlapgap,4],
            [wall-1-overlapgap,5],
            [wall-overlapgap,6],
            [wall-1-overlapgap,7],
            [0,7]
        ]);
}

module rails_bottom() {
    // Front.
    translate([outside[0]-wfh,0,wall_h_bottom])
    rotate([0,0,90])
        railseed(wph-wfh);

    // Rear.
    translate([wfh,outside[1],wall_h_bottom])
    rotate([0,0,-90])
        railseed(wph-wfh);
}

module rails_top() {
    // Front.
    translate([wfh,wall+rail_engage_w,wall_h_top])
    rotate([0,0,-90])
        union() {
            railseed(wph-wfh);
            // Close out rail for printing.
            translate([0,wall-wfh,3])
                cube([wall,wfh-wall,2-overlapgap]);
        }

    
    // Rear.
    translate([outside[0]-wfh,outside[1]-wall-rail_engage_w,wall_h_top])
    rotate([0,0,90])
        union() {
            railseed(wph-wfh);
            // Close out rail for printing.
            translate([0,wph-wfh,3])
                cube([wall,wfh-wall,2-overlapgap]);
        }
}

module bump(length) {
    translate([0,length+bump_inset_l,-bump_r])
    rotate([90,0,0])
    linear_extrude(length)
        polygon([[bump_r,0],[bump_r*2,0],[bump_r*3,bump_r],[0,bump_r]]);
}

module bumps_bottom() {
    lside=outside[2]-bump_inset_l*2;

    // Front bumps.
    translate([bump_w+2*bump_r+3*bump_inset_x,0,-.5])
    rotate([90,0,180])
        bump(lside);

    translate([2*bump_w+4*bump_r+4*bump_inset_x,0,-.5])
    rotate([90,0,180])
        bump(lside);
    
    // Back bumps.
    translate([bump_r/2+3*bump_inset_x,outside[1],-.5])
    rotate([90,0,0])
        bump(lside);

    translate([bump_r/2+bump_w+2*bump_r+4*bump_inset_x,outside[1],-.5])
    rotate([90,0,0])
        bump(lside);

    l=outside[1]-bump_inset_l*2;

    // Bottom bumps.
    translate([outside[0]-wfh-bump_w-2*bump_r-2,0,0])
        bump(l);
    translate([outside[0]-wfh-2*bump_w-4*bump_r-bump_inset_x-2,0,0])
        bump(l);
}

module bumps_top() {
    l=outside[1]-bump_inset_l*2;
    
    // Top bumps.
    translate([outside[0]-wfh-bump_w-2*bump_r-2,0,0])
        bump(l);
    translate([outside[0]-wfh-2*bump_w-4*bump_r-bump_inset_x-2,0,0])
        bump(l);
}

module _stop_top(y) {
    translate([outside[0]-wall-stop_w, y, wall])
    translate([stop_w/2, 0, 0])
    difference() {
        rotate([-90, 0, 0])
            cylinder(stop_l, stop_w/2, stop_w/2, $fn=stop_fn);

        translate([-stop_w/2, -delta, -stop_w/2])
            cube([stop_w, stop_l+2*delta, stop_w/2+delta]);
    }
}

module stop_top() {
    _stop_top(wall+rail_engage_w);
    _stop_top(wall+cavity[1]-stop_l-rail_engage_w);
}

module _stop_bottom(y) {
    translate([wall, y, outside[2]-2*stop_w-wall])
    difference() {
        cube([1.5*stop_w, stop_l, 2*stop_w]);

        translate([stop_w/2, -delta, 2*stop_w])
        rotate([-90, 0, 0])
            cylinder(stop_l+2*delta, stop_w/2, stop_w/2, $fn=stop_fn);
    }
}

module stop_bottom() {
    _stop_bottom(wall+rail_engage_w);
    _stop_bottom(wall+cavity[1]-stop_l-rail_engage_w);
}

module box_bottom(stops) {
    container(wall_h_bottom, top=false);
    bumps_bottom();
    rails_bottom();
    if (stops) {
        stop_bottom();
    }
}

module box_top(stops) {
    container(wall_h_top, top=true);
    bumps_top();
    rails_top();
    if (stops) {
        stop_top();
    }
}

module full_box(print, stops) {
    if (print) {
        // Bottom box.
        translate([0, outside[1], 0])
        rotate([0,-90,180])
            box_bottom(stops);
        
        // Top box.
        translate([-1, 0, 0])
        translate([-bump_r*2, 0, 0])
        rotate([0,-90,0])
            box_top(stops);
    } else {
        // Bottom box.
        box_bottom(stops);
        
        // Top box.
        translate([16,0,0])
        translate([outside[0],0,outside[2]])
        rotate([0,180,0])
            box_top(stops);
    }
}

full_box(print=true, stops=!true);

