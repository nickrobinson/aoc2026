const std = @import("std");
const expect = std.testing.expect;

const commands = "roygbv";

pub fn calculateDistance(program: []const u8) usize {
    var distance: usize = 0;
    var pos: usize = 0;
    for (program) |command| {

        // You have to advance
        if (command == commands[pos]) {
            pos += 1;
            distance += 1;
        }

        while (command != commands[pos]) {
            distance += 1;
            pos = (pos + 1) % commands.len;
        }
    }
    return distance;
}

// The algorithm is that the next best character to draw is always
// whatever you would find by walking the available commands backwards
pub fn calculateOptimalProgram(comptime program: []const u8) usize {
    const optimalCommands = "rvbgyo";

    var improvedProgram: [program.len]u8 = @splat(0);
    var improvedIndex: usize = 0;

    for (optimalCommands) |optimalCommand| {
        for (program) |command| {
            if (command == optimalCommand) {
                improvedProgram[improvedIndex] = command;
                improvedIndex += 1;
            }
        }
    }

    return calculateDistance(&improvedProgram);
}

test "basic program" {
    const program = "roygbv";
    const distance = calculateDistance(program);
    try expect(distance == 11);
}

test "basic program two" {
    const program = "vbgyor";
    const distance = calculateDistance(program);
    try expect(distance == 30);
}

test "basic program three" {
    const program = "vvvvvv";
    const distance = calculateDistance(program);
    try expect(distance == 35);
}

pub fn main() !void {
    const program = "yrrvoovroovyyvvrgvryrrygrryorrvrrovryroyyvoyrorgggoygrrrryyvrrryryogrovvgogvvvyvroroyrooygyyvyygyogyrvyyryyyogvrrygygyroygygrgyorgooyovgvvyrgyrygvgyogrvgrrvyrrgvovvvyyggorvvrryrygyrryyyyggoyyrgyyorvyororovygrrgvogyroogyrvrrrygyvryvryrvgrvggrrrrrrroryrvygrrvgryrvyygovgyyoyrrrvvrrrrvgryrrgyoorgrroyvvvgryyrryyyryyovvvoryvovoyrgryvvgrrggyrvryyvygvyrrrygyyoryrvrrrorryyryvvrggyygyoyvvgvgvvvovrvryvrrrrryvrrgryyvyvyryvovvoryvvgryvrorrrryrrvvyvororggrrvvrvggyvrvyrrvrroyyygryrgyvrroygoyygvvyvyvgrvgrvyovyrrryyoryvrrgoyoyyrrovryovryyoryyroggrrororyrrggovvyovyorrvrryyyorygyyrvrgroovyoyryvrgyorvvgvyryvvgrygyvyyrvovooyvyrvyyrryvvvyrvvyyyoyvvggygyvvrrrrorgyyvgroryvyyovroyrrvgvvvvvoorrvyvygvvyrrooryvvgyvyrrororvrgrogogyrrgvygorrggvyyyoyrrrrrrvyyvggvyyovrrvygyoggyyyoyyvgrvgroyvyvoovvryyyyyogvryvyvrvvvygorvrgvrovryroyoyyvvoyyogyrrrvryryryvyvyyyyyorgyyrgoyroyvovgyrryyrovgvggryvoggryrvrvrrrggyogyrrrrovrovyyyorrgyoygvvyyyvrrovggorgrvyroyyvvyrrrgvvyroryrovrrrggryvrrryoryyorroyyyyooroogvvovyvgrryrgoyoyyyyyvvgyovyrvroryyvrrrygoyryrrvorvyygvrvgyyrrvyroyy";
    std.debug.print("Distance - Part 1: {d}\n", .{calculateDistance(program)});
    std.debug.print("Distance - Part 2: {d}\n", .{calculateOptimalProgram(program)});
}
