import Testing
@testable import ArcadeCore

@Test func circleBoxCollision() {
    let b = Box(x: 0, y: 0, w: 10, h: 10)
    #expect(circleHitsBox(Saw(x: 5, y: 5, r: 1), b))
    #expect(circleHitsBox(Saw(x: 13, y: 5, r: 4), b))
    #expect(!circleHitsBox(Saw(x: 13, y: 13, r: 4), b)) // corner miss: distance √18 > 4
}

@Test func sawOnPlayerEndsGame() {
    for kind in GameKind.allCases {
        var g = kind.make()
        g.saws = [Saw(x: g.player.x + g.player.w / 2, y: g.player.y + g.player.h / 2, r: 10)]
        g.step(1.0 / 120)
        #expect(g.isOver, "\(kind)")
    }
}

@Test func runnerJumpsOnlyFromGround() {
    var g = SawRunner()
    let y0 = g.player.y
    g.tap()
    g.step(0.05)
    #expect(g.player.y < y0)
    let vy = g.vy
    g.tap() // mid-air: ignored
    #expect(g.vy == vy)
    for _ in 0..<200 { g.step(0.005) }
    #expect(g.player.y == y0)
}

@Test func flipReachesCeiling() {
    var g = GravityFlip()
    g.tap()
    for _ in 0..<120 { g.step(1.0 / 120) }
    #expect(g.player.y == GravityFlip.ceiling)
}

@Test func orbitReverses() {
    var g = Orbit()
    g.tap()
    #expect(g.dir == -1)
}

@Test func offscreenSawsAreCulled() {
    var g = SawRunner()
    g.saws = [Saw(x: -100, y: 0, r: 5)]
    g.step(0.001)
    #expect(g.saws.isEmpty)
}
