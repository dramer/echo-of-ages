//
//  EchoOfAgesTests.swift
//  EchoOfAgesTests
//
//  Created by David Ramer on 4/2/26.
//

import Foundation
import Testing
@testable import EchoOfAges

// MARK: - Egypt

struct EgyptianPuzzleTests {

    private func answers(_ level: Level) -> Int {
        var given = [GridPosition: Glyph]()
        for pos in level.fixedPositions { given[pos] = level.solution[pos.row][pos.col] }
        return EgyptianGenerator.countSolutions(given: given, glyphs: level.availableGlyphs,
                                                rows: level.rows, cols: level.cols, variant: level.variant)
    }

    @Test(arguments: Level.allLevels.map(\.id))
    func everyBoardHasOneAnswer(id: Int) throws {
        let template = try #require(Level.allLevels.first { $0.id == id })
        for _ in 0..<5 { #expect(answers(EgyptianGenerator.refresh(template)) == 1) }
    }

    @Test(arguments: Level.allLevels.map(\.id))
    func rearrangedBoardKeepsItsOneAnswer(id: Int) throws {
        let template = try #require(Level.allLevels.first { $0.id == id })
        for _ in 0..<5 {
            let before = EgyptianGenerator.refresh(template)
            let after = EgyptianGenerator.reanchor(before)
            #expect(after.solution == before.solution)
            #expect(after.fixedPositions != before.fixedPositions)
            #expect(answers(after) == 1)
            for pos in after.fixedPositions {
                #expect(after.initialGrid[pos.row][pos.col] == after.solution[pos.row][pos.col])
            }
        }
    }
}

// MARK: - Norse

struct NorsePuzzleTests {

    /// A Norse board may have several routes. The game accepts any that follows its rules,
    /// so what matters is that each generated board has at least one.
    @Test(arguments: [(1, 3, 0), (2, 3, 0), (3, 3, 1), (4, 2, 2), (5, 2, 3)])
    func everyBoardHasARoute(id: Int, runes: Int, carved: Int) throws {
        let level = try #require(PathLevel.allLevels.first { $0.id == id })
        for _ in 0..<20 {
            let path = try #require(PathGenerator.generatePath(rows: level.rows, cols: level.cols,
                                                               blockedCells: level.blockedCells))
            let waypoints = PathGenerator.placeWaypoints(on: path, runeCount: runes, directionalCount: carved)
            #expect(waypoints.count == runes + carved)
            #expect(level.withGeneratedPath(solution: path, waypoints: waypoints).isSolved(path))
        }
    }


    /// Carved stones are saved without their direction, so it must be recoverable from the path.
    @Test func carvedStoneDirectionComesBackFromThePath() throws {
        for template in PathLevel.allLevels {
            let path = try #require(PathGenerator.generatePath(
                rows: template.rows, cols: template.cols, blockedCells: template.blockedCells))
            for wp in PathGenerator.placeWaypoints(on: path, runeCount: 2, directionalCount: 3) {
                #expect(wp.rune.isEmpty == wp.isDirectional)
                if wp.isDirectional {
                    #expect(PassThroughType.along(path, at: wp.pathIndex) == wp.passThrough)
                }
            }
        }
    }
}

// MARK: - Story

struct StoryTests {

    @Test(arguments: CivilizationID.allCases)
    func diaryMarkIsTheMarkOnTheTablet(civ: CivilizationID) {
        #expect(TreeOfLifeKeys.produced(by: civ) == TreeOfLifeKeys.treePartSymbol(for: civ))
    }

    @Test func everyMarkIsDifferent() {
        #expect(Set(TreeOfLifeKeys.masterMindSymbols).count == 7)
    }

    @Test(arguments: [CivilizationID.norse, .sumerian, .maya, .celtic])
    func openingPuzzleOffersTheMarkItNeeds(civ: CivilizationID) throws {
        let needed = try #require(TreeOfLifeKeys.required(by: civ))
        #expect(TreeOfLifeKeys.choices(for: civ).contains(needed))
    }

    @Test func chineseOpeningPiecesCarryTheMayaAndCelticMarks() {
        let carved = Set(ChineseBoxLevel.level1.pieces.compactMap(\.gateMarkSymbol))
        #expect(carved == Set(TreeOfLifeKeys.chinaRequiredKeys))
    }

    @Test func rimNamesTheTreePartsInTabletOrder() throws {
        let parts: [CivilizationID: String] = [
            .sumerian: "bough", .maya: "water", .egyptian: "trunk",
            .norse: "roots", .celtic: "frond", .chinese: "sun",
        ]
        var from = TreeOfLifeKeys.rimInscription.startIndex
        for civ in TreeOfLifeKeys.tabletOrder {
            let part = try #require(parts[civ])
            let found = try #require(TreeOfLifeKeys.rimInscription.range(
                of: part, range: from..<TreeOfLifeKeys.rimInscription.endIndex))
            from = found.upperBound
        }
    }

    @Test(arguments: CivilizationID.allCases)
    func everyPuzzleHasADiaryChapter(civ: CivilizationID) throws {
        for level in 1...5 {
            let chapter = try #require(DiaryChapter(DiaryChapterID(civ: civ, level: level)))
            #expect(!chapter.message.isEmpty)
            if civ != .celtic { #expect(chapter.notes?.isEmpty == false) }
        }
        #expect(DiaryChapter(DiaryChapterID(civ: civ, level: 6)) == nil)
    }
}

// MARK: - Maya

struct MayanPuzzleTests {

    @Test func everyBoardCanBeWorkedOut() {
        for _ in 0..<50 {
            let boards = [MayanLevel.generateLevel1(), .generateLevel2(), .generateLevel3(),
                          .generateLevel4(), .generateLevel5()]
            for board in boards { #expect(board.isSolvableByLogic, "Level \(board.id)") }
        }
    }
}

// MARK: - Sumerian

struct SumerianPuzzleTests {

    private func anchorsAgree(_ key: [CuneiformGlyph: CuneiformGlyph], _ level: SumerianLevel) -> Bool {
        level.revealedPositions.allSatisfy { key[level.encodedSequence[$0]] == level.solution[$0] }
    }

    /// Only the honest scribe agrees with the anchors and never uses a sign twice.
    @Test(arguments: 1...4)
    func evidenceLeavesOnlyTheHonestScribe(id: Int) throws {
        let level = try #require(SumerianLevel.allLevels.first { $0.id == id })
        let left = level.scribes.filter { scribe in
            let key = Dictionary(uniqueKeysWithValues: scribe.claims.map { ($0.encoded, $0.decoded) })
            return Set(key.values).count == level.symbols.count && anchorsAgree(key, level)
        }
        #expect(left.count == 1)
        #expect(left.first?.isTruthful == true)
    }

    /// The last tablet has no scribes: the clues say the cipher is one chain from AN to A.
    @Test func lastTabletHasOneKey() throws {
        let level = try #require(SumerianLevel.allLevels.last)
        var chains: [[CuneiformGlyph]] = [[.an]]
        for _ in 1..<level.symbols.count {
            chains = chains.flatMap { chain in
                level.symbols.filter { !chain.contains($0) }.map { chain + [$0] }
            }
        }
        let keys = chains.filter { $0.last == .a }.map { chain in
            Dictionary(uniqueKeysWithValues: zip(chain, chain.dropFirst() + [.an]))
        }.filter { anchorsAgree($0, level) }
        #expect(keys == [level.cipherKey])
    }
}

// MARK: - Celtic

struct CelticPuzzleTests {

    @Test(arguments: CelticDifficulty.all.map(\.id))
    func everyStoneHasOneAnswer(id: Int) throws {
        let difficulty = try #require(CelticDifficulty.all.first { $0.id == id })
        for _ in 0..<10 {
            let p = CelticGenerator.generate(difficulty: difficulty)
            #expect(p.fixedCells.count < p.rows * p.cols)
            #expect(CelticGenerator.countSolutions(rows: p.rows, cols: p.cols, rowSums: p.rowSums, colSums: p.colSums,
                                                   givenValues: p.fixedValues, mechanic: p.mechanic) == 1)
            #expect(p.isSolved(p.solution.map { $0.map { OghamGlyph.from(value: $0) } }))
        }
    }

    /// Dull stones are common on the small boards, so this needs many of them to mean anything.
    @Test(arguments: [(1, 2000), (2, 300), (3, 50), (4, 50), (5, 50)])
    func noStoneArrivesSolved(id: Int, count: Int) throws {
        let difficulty = try #require(CelticDifficulty.all.first { $0.id == id })
        for _ in 0..<count {
            let p = CelticGenerator.generate(difficulty: difficulty)
            let blanks = p.solution.indices.flatMap { r in
                (0..<p.cols).filter { p.isCanonical(col: $0) && !p.fixedCells.contains(CelticCellCoord(row: r, col: $0)) }
            }.count
            #expect(blanks >= difficulty.targetBlanks * 6 / 10)
        }
    }

    /// With no tries left, the generator still leaves a mark to work out, and one answer.
    @Test(arguments: CelticDifficulty.all.map(\.id))
    func lastResortStoneStillHasAPuzzle(id: Int) throws {
        let difficulty = try #require(CelticDifficulty.all.first { $0.id == id })
        for _ in 0..<50 {
            let p = CelticGenerator.generate(difficulty: difficulty, tries: 0)
            #expect(p.fixedCells.count < p.rows * p.cols)
            #expect(CelticGenerator.countSolutions(rows: p.rows, cols: p.cols, rowSums: p.rowSums, colSums: p.colSums,
                                                   givenValues: p.fixedValues, mechanic: p.mechanic) == 1)
        }
    }
}

// MARK: - Chinese

struct ChinesePuzzleTests {

    @Test(arguments: ChineseBoxLevel.allLevels.map(\.id))
    func everyTrayCanBeFilled(id: Int) throws {
        let level = try #require(ChineseBoxLevel.allLevels.first { $0.id == id })
        #expect(level.isSolved(level.solutionPlacements))
    }
}

// MARK: - Decipher

/// Placing the last piece normally finishes a level. These cover a board that is already
/// correct when Decipher is pressed: the foreign mark was put right after the grid was
/// full, or the board came back from a save.
@MainActor @Suite(.serialized)
struct DecipherTests {

    /// Runs with no saved progress, then puts back whatever was there.
    private func withEmptySaves(_ body: () throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        func savedKeys() -> [String] { defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix("EOA_") } }
        let before = savedKeys().map { ($0, defaults.object(forKey: $0)) }
        savedKeys().forEach(defaults.removeObject)
        defer {
            savedKeys().forEach(defaults.removeObject)
            before.forEach { defaults.set($0.1, forKey: $0.0) }
        }
        try body()
    }

    private func setMark(correct: Bool, for civ: CivilizationID, in game: GameState) throws {
        let required = try #require(TreeOfLifeKeys.required(by: civ))
        let choices = TreeOfLifeKeys.choices(for: civ)
        game.mysteryMarkIndex[civ] = try #require(choices.firstIndex { ($0 == required) == correct })
    }

    private func solveCeltic(_ game: GameState) throws {
        let puzzle = try #require(game.celticCurrentPuzzle)
        game.celticPlayerGrid = puzzle.solution.map { $0.map { OghamGlyph.from(value: $0) } }
    }

    private func solveMaya(_ game: GameState) {
        let level = game.mayanCurrentLevel
        game.mayanPlayerGrid = level.cycles.map { cycle in (0..<level.sequenceLength).map { cycle.symbol(at: $0) } }
    }

    // MARK: The mark is corrected after the grid is full

    @Test func celticMarkCorrectedAfterTheGridIsFull() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadCelticLevel(0)
            try solveCeltic(game)
            try setMark(correct: false, for: .celtic, in: game)
            game.verifyCelticPlacement()
            #expect(!game.celticPendingComplete)
            try setMark(correct: true, for: .celtic, in: game)
            game.verifyCelticPlacement()
            #expect(game.celticPendingComplete)
            #expect(!game.needsKeyGate(for: .celtic))
        }
    }

    @Test func mayaMarkCorrectedAfterTheGridIsFull() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadMayanLevel(0)
            solveMaya(game)
            try setMark(correct: false, for: .maya, in: game)
            game.verifyMayanPlacement()
            #expect(!game.mayanPendingComplete)
            try setMark(correct: true, for: .maya, in: game)
            game.verifyMayanPlacement()
            #expect(game.mayanPendingComplete)
            #expect(!game.needsKeyGate(for: .maya))
        }
    }

    // MARK: A correct board comes back from a save

    @Test func restoredEgyptianBoardCompletes() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadLevel(4)
            game.playerGrid = game.currentLevel.solution.map { $0.map { Optional($0) } }
            game.saveEgyptianState()
            game.loadLevel(4)
            #expect(game.restoreEgyptianState() != nil)
            game.verifyPlacement()
            #expect(game.isAnimatingCompletion)
        }
    }

    @Test func restoredNorsePathCanBeWalkedAgain() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadNorseLevel(1)
            game.norsePath = game.norseCurrentLevel.solution
            game.saveNorseState()
            game.loadNorseLevel(1)
            #expect(game.restoreNorseState() != nil)
            for step in game.norseCurrentLevel.solution { game.tapNorseCell(at: step) }
            #expect(game.norseIsAnimatingCompletion)
        }
    }

    @Test func restoredSumerianTabletCompletes() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadSumerianLevel(4)
            game.playerSumerianDecoded = game.sumerianCurrentLevel.solution.map { Optional($0) }
            game.saveSumerianState()
            game.loadSumerianLevel(4)
            #expect(game.restoreSumerianState() != nil)
            game.verifySumerianPlacement()
            #expect(game.sumerianUnlockedLevels.contains(5))
        }
    }

    @Test(arguments: 0..<5)
    func restoredMayanBoardCompletes(index: Int) throws {
        try withEmptySaves {
            let game = GameState()
            game.loadMayanLevel(index)
            solveMaya(game)
            game.saveMayanState()
            game.loadMayanLevel(index)
            #expect(game.restoreMayanState() != nil)
            if index == 0 { try setMark(correct: true, for: .maya, in: game) }
            game.verifyMayanPlacement()
            #expect(game.mayanPendingComplete)
        }
    }

    @Test(arguments: 0..<5)
    func restoredCelticStoneCompletes(index: Int) throws {
        try withEmptySaves {
            let game = GameState()
            game.loadCelticLevel(index)
            try solveCeltic(game)
            game.saveCelticState()
            game.loadCelticLevel(index)
            #expect(game.restoreCelticState() != nil)
            if index == 0 { try setMark(correct: true, for: .celtic, in: game) }
            game.verifyCelticPlacement()
            #expect(game.celticPendingComplete)
        }
    }

    @Test(arguments: 0..<5)
    func restoredChineseTrayCompletes(index: Int) throws {
        try withEmptySaves {
            let game = GameState()
            game.loadChineseLevel(index)
            game.chinesePlacedPieces = game.chineseCurrentLevel.solutionPlacements
            game.saveChineseState()
            game.loadChineseLevel(index)
            #expect(game.restoreChineseState() != nil)
            game.completeChineseLevelIfSolved()
            #expect(game.chinesePendingComplete)
        }
    }

    // MARK: Mistakes are remembered after a relaunch

    @Test func mistakesAreSavedWhenTheLevelIsFinished() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadSumerianLevel(4)
            let answer = game.sumerianCurrentLevel.solution
            game.playerSumerianDecoded = answer.reversed().map { Optional($0) }
            game.verifySumerianPlacement()
            game.playerSumerianDecoded = answer.map { Optional($0) }
            game.verifySumerianPlacement()

            game.loadMayanLevel(1)
            solveMaya(game)
            let answers = game.mayanPlayerGrid
            game.mayanPlayerGrid = answers.map { row in
                row.map { mark in MayanGlyph.allCases.first { $0 != mark } }
            }
            game.verifyMayanPlacement()
            #expect(!game.mayanPendingComplete)
            game.mayanPlayerGrid = answers
            game.verifyMayanPlacement()

            let relaunched = GameState()
            #expect(relaunched.civsWithDecipherErrors == [.sumerian, .maya])
            #expect(relaunched.sumerianUnlockedLevels == [5])
        }
    }

    // MARK: An unfinished board does not complete

    @Test func decipherNeverCompletesAnUnfinishedBoard() throws {
        try withEmptySaves {
            let game = GameState()
            game.loadMayanLevel(1)
            game.verifyMayanPlacement()
            #expect(!game.mayanPendingComplete)
            game.loadCelticLevel(1)
            game.verifyCelticPlacement()
            #expect(!game.celticPendingComplete)
            game.loadChineseLevel(1)
            game.completeChineseLevelIfSolved()
            #expect(!game.chinesePendingComplete)
        }
    }
}

// MARK: - Screen widths

/// Every board must fit inside its screen's margins. Widths and heights are in points.
struct PuzzleLayoutTests {

    /// Inside the safe area. iPhone Duo keeps about 84 pt on the right for the clock.
    static let screens: [(width: CGFloat, height: CGFloat)] = [
        (375, 647), (390, 763), (402, 778), (440, 860),      // iPhone SE to Pro Max
        (382, 657)                                           // iPhone Duo, closed
    ]

    /// iPhone Duo open, then iPad mini, 11-inch and 13-inch in landscape.
    static let wideScreens = [CGSize(width: 867, height: 648), CGSize(width: 1133, height: 700),
                              CGSize(width: 1210, height: 790), CGSize(width: 1366, height: 980),
                              CGSize(width: 1376, height: 988)]

    @Test(arguments: screens)
    func boardsFitOnIPhone(width: CGFloat, height: CGFloat) {
        for level in Level.allLevels {
            let cell = PuzzleLayout.gridCell(columns: level.cols, rows: level.rows, spacing: 6,
                                             availableWidth: width - 32, availableHeight: 600, maxCell: 80)
            #expect(PuzzleLayout.gridWidth(cell: cell, columns: level.cols, spacing: 6) <= width - 32 + 0.01)
        }
        for level in PathLevel.allLevels {
            let cell = PuzzleLayout.gridCell(columns: level.cols, rows: level.rows, spacing: 5,
                                             availableWidth: width - 32, availableHeight: 600, maxCell: 80)
            #expect(PuzzleLayout.gridWidth(cell: cell, columns: level.cols, spacing: 5) <= width - 32 + 0.01)
        }
        #expect(PuzzleLayout.mayaWheel(width: width, height: height, isPhone: true) + 28 <= width - 36)
        #expect(PuzzleLayout.mayaTurningWheel(width: width) + 28 <= width - 36)
        for stone in CelticDifficulty.all {
            let cell = PuzzleLayout.celticCell(width: width, columns: stone.cols, margins: PuzzleLayout.celticMargins)
            #expect(cell >= 44)
            #expect(PuzzleLayout.celticCardWidth(cell: cell, columns: stone.cols,
                                                 scale: PuzzleLayout.celticScale(width: width)) <= width - 32)
        }
        for tray in ChineseBoxLevel.allLevels {
            let cell = PuzzleLayout.chineseCell(width: width, columns: tray.cols)
            #expect(CGFloat(tray.cols) * cell + PuzzleLayout.chineseFrame <= width - 36 + 0.01)
        }
    }

    @Test(arguments: screens)
    func phonesInPortraitStackTheControls(width: CGFloat, height: CGFloat) {
        #expect(!PuzzleLayout.isSideBySide(CGSize(width: width, height: height)))
    }

    @Test(arguments: wideScreens)
    func boardsFitTheColumnBesideTheControls(screen: CGSize) {
        #expect(PuzzleLayout.isSideBySide(screen))
        let column = PuzzleLayout.boardColumn(width: screen.width)
        let panel  = screen.width - column - 1
        let isLarge = screen.width >= 1366
        for stone in CelticDifficulty.all {
            let cell  = PuzzleLayout.celticColumnCell(screen, columns: stone.cols, rows: stone.rows)
            let scale = PuzzleLayout.celticScale(width: column)
            #expect(cell >= 60)
            #expect(PuzzleLayout.celticCardWidth(cell: cell, columns: stone.cols, scale: scale) <= column)
            #expect(CGFloat(stone.rows) * cell
                    + PuzzleLayout.celticHeightExtras(rows: stone.rows, scale: scale) <= screen.height)
            if isLarge { #expect(cell == 160) }   // The 13-inch screens are in the App Store pictures
        }
        if isLarge { #expect(PuzzleLayout.celticPanelScale(width: screen.width) == 2) }
        for tray in ChineseBoxLevel.allLevels {
            let cell = PuzzleLayout.chineseCell(width: column - 36, columns: tray.cols)
            #expect(CGFloat(tray.cols) * cell + PuzzleLayout.chineseFrame <= column - 36 + 0.01)
            #expect(CGFloat(tray.rows) * cell + PuzzleLayout.chineseFrame + 50 <= screen.height)
            if screen.width >= 1000 { #expect(CGFloat(tray.cols) * cell == 560) }
        }
        #expect(panel - 92 >= 267)   // Six small Chinese pieces in one row
        let wheel = PuzzleLayout.mayaColumnWheel(screen)
        #expect(wheel + 28 <= column)
        if isLarge { #expect(wheel == 600) }
    }
}
