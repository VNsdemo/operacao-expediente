import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "scripts/ui/main.gd").read_text(encoding="utf-8")
BOARD = (ROOT / "scripts/ui/widgets/factory_board.gd").read_text(encoding="utf-8")
BOARD_SCENE = (ROOT / "scenes/components/factory_board.tscn").read_text(encoding="utf-8")


class ResponsiveLayoutContractTests(unittest.TestCase):
    def test_topbar_wraps_instead_of_squeezing(self):
        self.assertIn("HFlowContainer.new()", MAIN)
        self.assertIn("crumb_box.custom_minimum_size.x = 180", MAIN)
        self.assertIn("panel.custom_minimum_size.x = 100", MAIN)
        self.assertNotIn("_add_flex(top_row)", MAIN)

    def test_labels_have_a_minimum_width(self):
        self.assertIn("label.custom_minimum_size.x = clampf(measured_width, 56.0, 180.0)", MAIN)
        self.assertNotIn("var top_level: Label", MAIN)
        self.assertIn("var top_level_label: Label", MAIN)

    def test_grids_use_available_width(self):
        self.assertIn("func _content_columns(", MAIN)
        self.assertIn("func _on_root_resized()", MAIN)
        self.assertNotIn(".columns = 4", MAIN)
        self.assertNotIn(".columns = 3", MAIN)
        self.assertNotIn(".columns = 2", MAIN)

    def test_factory_stacks_in_compact_windows(self):
        self.assertIn("func _is_compact_layout()", MAIN)
        self.assertIn("VBoxContainer.new() if _is_compact_layout() else HBoxContainer.new()", MAIN)
        self.assertIn("board.custom_minimum_size = Vector2(0, 520)", MAIN)

    def test_isometric_grid_scales_with_board_width(self):
        self.assertIn("func _tile_dimensions() -> Vector2:", BOARD)
        self.assertIn("resized.connect(_on_resized)", BOARD)
        self.assertNotIn("Vector2(740, 520)", BOARD)
        self.assertIn("custom_minimum_size = Vector2(0, 520)", BOARD)
        self.assertIn("custom_minimum_size = Vector2(0, 520)", BOARD_SCENE)


if __name__ == "__main__":
    unittest.main()
