import Foundation

/// Run along the floor and jump. Low saws: jump. High saws: stay down.
public struct SawRunner: SawGame {
    public static let ground = 150.0
    public private(set) var player = Box(x: 48, y: ground - 16, w: 16, h: 16)
    public var saws: [Saw] = []
    public var guides: [Guide] { [.line(y: Self.ground)] }
    public private(set) var score = 0
    public private(set) var isOver = false
    var vy = 0.0, elapsed = 0.0, spawnIn = 1.2

    public init() {}

    var grounded: Bool { player.y >= Self.ground - player.h }

    public mutating func tap() { if grounded { vy = -470 } }

    public mutating func step(_ dt: Double) {
        guard !isOver else { return }
        elapsed += dt
        vy += 1500 * dt
        player.y = min(player.y + vy * dt, Self.ground - player.h)
        if grounded && vy > 0 { vy = 0 }

        let speed = min(150 + elapsed * 5, 340)
        spawnIn -= dt
        if spawnIn <= 0 {
            let r = Double.random(in: 10...16)
            let high = elapsed > 8 && Double.random(in: 0...1) < 0.25
            saws.append(Saw(x: worldWidth + r, y: high ? Self.ground - 58 : Self.ground - r * 0.5,
                            r: r, vx: -speed))
            spawnIn = Double.random(in: 170...320) / speed // gap in pixels, so it stays fair at any speed
        }
        moveSaws(dt)
        score = Int(elapsed * 10)
        isOver = isHit
    }
}

/// Fall to the floor or the ceiling; each tap flips gravity.
public struct GravityFlip: SawGame {
    public static let floor = 150.0, ceiling = 30.0
    public private(set) var player = Box(x: 60, y: floor - 14, w: 14, h: 14)
    public var saws: [Saw] = []
    public var guides: [Guide] { [.line(y: Self.floor), .line(y: Self.ceiling)] }
    public private(set) var score = 0
    public private(set) var isOver = false
    public private(set) var down = true
    var vy = 0.0, elapsed = 0.0, spawnIn = 1.2

    public init() {}

    public mutating func tap() { down.toggle() }

    public mutating func step(_ dt: Double) {
        guard !isOver else { return }
        elapsed += dt
        vy += (down ? 1 : -1) * 1800 * dt
        player.y += vy * dt
        if player.y > Self.floor - player.h { player.y = Self.floor - player.h; vy = 0 }
        if player.y < Self.ceiling { player.y = Self.ceiling; vy = 0 }

        let speed = min(140 + elapsed * 5, 320)
        spawnIn -= dt
        if spawnIn <= 0 {
            let onFloor = Bool.random()
            saws.append(Saw(x: worldWidth + 20, y: onFloor ? Self.floor : Self.ceiling,
                            r: Double.random(in: 12...20), vx: -speed))
            spawnIn = Double.random(in: 140...280) / speed
        }
        moveSaws(dt)
        score = Int(elapsed * 10)
        isOver = isHit
    }
}

/// Circle a ring; saws fly through it from every side. Tap to reverse.
public struct Orbit: SawGame {
    public static let cx = 160.0, cy = 90.0, radius = 58.0
    public var saws: [Saw] = []
    public var guides: [Guide] { [.ring(x: Self.cx, y: Self.cy, r: Self.radius)] }
    public private(set) var score = 0
    public private(set) var isOver = false
    public private(set) var dir = 1.0
    var angle = -Double.pi / 2, elapsed = 0.0, spawnIn = 1.0

    public init() {}

    public var player: Box {
        Box(x: Self.cx + cos(angle) * Self.radius - 7, y: Self.cy + sin(angle) * Self.radius - 7, w: 14, h: 14)
    }

    public mutating func tap() { dir = -dir }

    public mutating func step(_ dt: Double) {
        guard !isOver else { return }
        elapsed += dt
        angle += dir * 2.6 * dt

        spawnIn -= dt
        if spawnIn <= 0 {
            let a = Double.random(in: 0..<(2 * .pi))
            let speed = min(55 + elapsed * 1.5, 120)
            saws.append(Saw(x: Self.cx + cos(a) * 130, y: Self.cy + sin(a) * 130,
                            r: Double.random(in: 8...12), vx: -cos(a) * speed, vy: -sin(a) * speed))
            spawnIn = Double.random(in: 0.7...1.3) * max(0.45, 1 - elapsed / 90)
        }
        moveSaws(dt)
        score = Int(elapsed * 10)
        isOver = isHit
    }
}
