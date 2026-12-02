import XCTest
import KeyLogicKit

/// KeyRouter が v2 の役（roles / layouts）を物理キーへ解決することのテスト
///
/// ルーティングは `hidToKey` だけを見るので、未解決の定義を渡すと親指キーなどの役が
/// どのキーにも載らない。ホストが `ExpandedKeymap` で先に畳み込む手順を知らなくても
/// 動くよう、`KeyRouter.init(definition:layout:)` が畳み込む。
@MainActor
final class KeyRouterLayoutTests: XCTestCase {

    private func nicola() throws -> KeymapDefinition {
        try XCTUnwrap(DefaultKeymaps.loadBundleKeymap("nicola"), "同梱の nicola.json が読めない")
    }

    private func hidToKey(_ router: KeyRouter) throws -> [HIDKeyCode: ChordKey] {
        guard case .chord(let config) = router.definition.behavior else {
            XCTFail("NICOLA は chord のはず")
            return [:]
        }
        return config.hidToKey
    }

    /// layout 無し: 役の既定候補（lang2 / lang1 等）にだけ親指が載る
    func testRolesFoldedWithoutLayout() throws {
        let map = try hidToKey(KeyRouter(definition: nicola()))
        XCTAssertNotNil(map[.keyboardLANG2], "左親指（holder1）が lang2 に載っていない")
        XCTAssertNotNil(map[.keyboardLANG1], "右親指（holder2）が lang1 に載っていない")
        XCTAssertNil(map[.keyboardSpacebar], "layout 無しで space に親指が載ってはいけない")
    }

    /// layout "us": layouts.us の追加バインド（space / rightAlt）にも同じ役が載る
    func testUSLayoutAddsThumbKeys() throws {
        let router = KeyRouter(definition: try nicola(), layout: "us")
        let map = try hidToKey(router)
        XCTAssertEqual(router.layout, "us")
        XCTAssertNotNil(map[.keyboardSpacebar])
        XCTAssertEqual(map[.keyboardSpacebar], map[.keyboardLANG2], "space は左親指と同じ役のはず")
        XCTAssertEqual(map[.keyboardRightAlt], map[.keyboardLANG1], "rightAlt は右親指と同じ役のはず")
    }

    /// 解決済みの定義を渡し直しても結果が変わらない（既存ホストの ExpandedKeymap 経由と両立）
    func testFoldingIsIdempotent() throws {
        let once = KeyRouter(definition: try nicola(), layout: "us")
        let twice = KeyRouter(definition: once.definition, layout: "us")
        let viaExpanded = KeyRouter(
            definition: ExpandedKeymap(definition: try nicola(), layout: "us").definition,
            layout: "us"
        )
        XCTAssertEqual(try hidToKey(once), try hidToKey(twice))
        XCTAssertEqual(try hidToKey(once), try hidToKey(viaExpanded))
    }

    /// 廃止 ID の読み替え先がすべて現行の組み込みキーマップに存在する
    func testLegacyEntryIDsPointToExistingKeymaps() {
        let builtinIDs = Set(DefaultKeymaps.allKeymaps.map(\.id))
        for (legacy, current) in KeymapManager.legacyEntryIDs {
            XCTAssertTrue(builtinIDs.contains(current), "\(legacy) → \(current) の読み替え先が無い")
            XCTAssertFalse(builtinIDs.contains(legacy), "\(legacy) はまだ現役の ID")
        }
    }
}
