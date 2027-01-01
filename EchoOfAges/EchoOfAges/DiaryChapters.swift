// DiaryChapters.swift
// EchoOfAges
//
// What the Field Diary shows for each puzzle, in one shape for all six civilizations.
//
//   DiaryChapterID — names one solved puzzle
//   DiaryChapter   — the page written when that puzzle is solved
//   FieldNotes     — clues for the puzzle being played now

import Foundation

// MARK: - Chapter ID

struct DiaryChapterID: Hashable {
    let civ: CivilizationID
    let level: Int      // 1-based level id within the civilization
}

// MARK: - Diary Chapter

struct DiaryChapter {
    let title: String
    let romanNumeral: String
    let scriptName: String
    /// The tablet's underlined letter. A civilization's five letters spell its part of the tree.
    let markedLetter: Character
    let message: String
    let notesTitle: String
    let notes: String?      // nil where no scholar's note was written (Celtic)

    /// Returns nil if the level does not exist.
    init?(_ id: DiaryChapterID) {
        scriptName = Civilization.all.first { $0.id == id.civ }?.scriptName ?? ""
        markedLetter = TreeOfLifeKeys.acrosticLetter(for: id.civ, levelIndex: id.level - 1)

        switch id.civ {
        case .egyptian:
            guard let l = Level.allLevels.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = (l.journalEntry.title, l.journalEntry.body)
        case .norse:
            guard let l = PathLevel.allLevels.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = (l.journalEntry.title, l.journalEntry.body)
        case .sumerian:
            guard let l = SumerianLevel.allLevels.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = (l.journalTitle, l.journalBody)
        case .maya:
            guard let l = MayanLevel.allLevels.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = (l.journalTitle, l.journalBody)
        case .celtic:
            guard let l = CelticDifficulty.all.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = ("", nil)
        case .chinese:
            guard let l = ChineseBoxLevel.allLevels.first(where: { $0.id == id.level }) else { return nil }
            (title, romanNumeral, message) = (l.title, l.romanNumeral, l.decodedMessage)
            (notesTitle, notes) = (l.journalTitle, l.journalBody)
        }
    }
}

// MARK: - Field Notes

struct FieldNotes {
    let title: String
    let romanNumeral: String
    let lore: String
    let inscriptions: [String]
    let acrosticLetter: Character

    init(_ l: Level)           { self.init(.egyptian, l.id, l.title, l.romanNumeral, l.lore, l.inscriptions) }
    init(_ l: PathLevel)       { self.init(.norse, l.id, l.title, l.romanNumeral, l.lore, l.inscriptions) }
    init(_ l: SumerianLevel)   { self.init(.sumerian, l.id, l.title, l.romanNumeral, l.lore, l.inscriptions) }
    init(_ l: MayanLevel)      { self.init(.maya, l.id, l.title, l.romanNumeral, l.lore, l.inscriptions) }
    init(_ l: ChineseBoxLevel) { self.init(.chinese, l.id, l.title, l.romanNumeral, l.lore, l.inscriptions) }
    // Celtic stones have no lore paragraph, so their rule stands in for it.
    init(_ l: CelticDifficulty) { self.init(.celtic, l.id, l.title, l.romanNumeral, l.mechanic.ruleLabel, l.inscriptions) }

    private init(_ civ: CivilizationID, _ level: Int, _ title: String, _ numeral: String,
                 _ lore: String, _ inscriptions: [String]) {
        self.title = title
        self.romanNumeral = numeral
        self.lore = lore
        self.inscriptions = inscriptions
        self.acrosticLetter = TreeOfLifeKeys.acrosticLetter(for: civ, levelIndex: level - 1)
    }
}
