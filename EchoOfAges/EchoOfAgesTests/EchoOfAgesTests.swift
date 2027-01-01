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
