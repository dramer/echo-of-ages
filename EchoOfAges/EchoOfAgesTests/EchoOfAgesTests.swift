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
}

// MARK: - Chinese

struct ChinesePuzzleTests {

    @Test(arguments: ChineseBoxLevel.allLevels.map(\.id))
    func everyTrayCanBeFilled(id: Int) throws {
        let level = try #require(ChineseBoxLevel.allLevels.first { $0.id == id })
        #expect(level.isSolved(level.solutionPlacements))
    }
}
