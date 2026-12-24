import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "scripts/ui/main.gd").read_text(encoding="utf-8")
BOARD = (ROOT / "scripts/ui/widgets/factory_board.gd").read_text(encoding="utf-8")


class TutorialAndJuiceContractTests(unittest.TestCase):
    def test_first_run_tutorial_and_manual_replay_exist(self):
        self.assertIn("func _start_tutorial_if_new()", MAIN)
        self.assertIn("func _open_tutorial()", MAIN)
        self.assertIn('tutorial_button.text = "▶  Ajuda e tutorial"', MAIN)
        self.assertIn('config.save("user://tutorial.cfg")', MAIN)

    def test_tutorial_is_short_and_teaches_the_real_game_loop(self):
        steps = MAIN.split("const TUTORIAL_STEPS := [", 1)[1].split("\\n]", 1)[0]
        self.assertEqual(steps.count('{"title"'), 4)
        self.assertIn("produção acontece automaticamente", steps)
        self.assertIn('"page":"floor"', steps)
        self.assertIn("1×", steps)

    def test_live_floor_page_is_available_and_refreshes(self):
        self.assertIn('"id":"floor"', MAIN)
        self.assertIn('"floor": _build_live_floor()', MAIN)
        self.assertIn("func _build_live_floor()", MAIN)
        self.assertIn('"overview", "floor", "production"', MAIN)

    def test_home_screen_has_a_clear_next_action(self):
        self.assertIn("func _build_next_action_panel()", MAIN)
        self.assertIn("func _recommended_action()", MAIN)
        self.assertIn("A produção roda sozinha", MAIN)
        self.assertIn('_navigate.bind("floor")', MAIN)

    def test_live_floor_explains_machines_and_staff(self):
        self.assertIn("EQUIPE NO TURNO", MAIN)
        self.assertIn("ESTAÇÕES DE TRABALHO", MAIN)
        self.assertIn("PRÓXIMO PASSO", MAIN)
        self.assertIn("func _draw_employees()", BOARD)
        self.assertIn("var live_view := false", BOARD)

    def test_tutorial_pauses_and_restores_simulation(self):
        self.assertIn("tutorial_previous_speed = float(GameState.simulation_speed)", MAIN)
        self.assertIn("Simulation.set_speed(0.0)", MAIN)
        self.assertIn("tutorial_previous_speed if tutorial_previous_speed > 0.0 else 1.0", MAIN)

    def test_page_and_toast_transitions_are_animated(self):
        self.assertIn('"modulate:a", 1.0, 0.22', MAIN)
        self.assertIn('"position", Vector2(-340, 84), 0.22', MAIN)

    def test_factory_has_ambient_motion_and_status_glow(self):
        self.assertIn("animation_time += delta", BOARD)
        self.assertIn("var bob := sin(animation_time", BOARD)
        self.assertIn("var glow_alpha :=", BOARD)
        self.assertIn("signal_alpha :=", BOARD)

    def test_success_notifications_trigger_feedback_effects(self):
        self.assertIn('if kind == "success":', MAIN)
        self.assertIn("func _celebrate_success()", MAIN)
        self.assertIn('"color:a", 0.0, 0.42', MAIN)
        self.assertIn('spark.text = "✦" if index % 3 == 0 else "·"', MAIN)
        self.assertIn('"modulate:a", 0.0, duration', MAIN)

    def test_active_machines_have_animated_work_sparks(self):
        self.assertIn("for spark_index: int in range(3):", BOARD)
        self.assertIn("var spark_position :=", BOARD)
        self.assertIn("var spark_alpha :=", BOARD)

    def test_build_preview_and_selection_pulse(self):
        self.assertIn("var preview_pulse :=", BOARD)
        self.assertIn("var selection_alpha :=", BOARD)


if __name__ == "__main__":
    unittest.main()
