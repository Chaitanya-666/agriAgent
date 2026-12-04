"""
tests/test_demo_preset.py
The opt-in demo preset (AGRIAGENT_DEMO=1 or ?demo=1) starts the app with Mock Mode off and
Crop Context = Sugar Beet. Without it the documented defaults stay: Mock Mode on, Cotton.
"""

import os
import unittest
from pathlib import Path
from unittest.mock import MagicMock, patch

from app.components import ui

APP = str(Path(__file__).resolve().parent.parent / "app" / "app.py")


def _env_without_preset():
    return {k: v for k, v in os.environ.items() if k != ui.DEMO_ENV_VAR}


@patch.object(ui, "st", None)  # the environment variable alone, without a Streamlit session
class TestDemoPresetSwitch(unittest.TestCase):
    def test_off_by_default(self):
        with patch.dict(os.environ, _env_without_preset(), clear=True):
            self.assertFalse(ui.demo_preset_active())

    def test_env_var_turns_it_on(self):
        for value in ("1", "true", "YES", " on "):
            with patch.dict(os.environ, {ui.DEMO_ENV_VAR: value}):
                self.assertTrue(ui.demo_preset_active(), value)

    def test_other_env_values_keep_it_off(self):
        for value in ("0", "", "false", "no"):
            with patch.dict(os.environ, {ui.DEMO_ENV_VAR: value}):
                self.assertFalse(ui.demo_preset_active(), value)


class TestSidebarDefaults(unittest.TestCase):
    """render_sidebar with a mocked Streamlit: which starting values the two controls get."""

    def _sidebar_calls(self, env):
        with patch.dict(os.environ, env, clear=True), patch("app.components.ui.st") as st:
            st.sidebar.checkbox = MagicMock(side_effect=lambda label, value, **kw: value)
            st.sidebar.selectbox = MagicMock(
                side_effect=lambda label, options, index, **kw: options[index]
            )
            st.sidebar.text_input = MagicMock(return_value="weed . sugar beet plant .")
            st.sidebar.slider = MagicMock(side_effect=[0.3, 10])
            result = ui.render_sidebar()
        return result, st

    def test_documented_defaults_without_preset(self):
        (mock_mode, crop, *_), st = self._sidebar_calls(_env_without_preset())
        self.assertTrue(mock_mode)
        self.assertEqual(crop, "Cotton")
        st.sidebar.caption.assert_not_called()

    def test_preset_starts_real_mode_on_sugar_beet(self):
        (mock_mode, crop, *_), st = self._sidebar_calls({**os.environ, ui.DEMO_ENV_VAR: "1"})
        self.assertFalse(mock_mode)
        self.assertEqual(crop, "Sugar Beet")
        st.sidebar.caption.assert_called_once()


def _stopped_run(**kwargs):
    """Stand-in for the pipeline: the preset test must not load the real models."""
    return {"error": "stubbed for the demo preset test"}


class TestDemoPresetHeadless(unittest.TestCase):
    """The real app/app.py under Streamlit's AppTest, so the widget labels and order are checked."""

    def setUp(self):
        try:
            from streamlit.testing.v1 import AppTest
        except ImportError:  # pragma: no cover
            self.skipTest("streamlit not installed")
        self.AppTest = AppTest

    def test_default_start_is_mock_and_cotton(self):
        with patch.dict(os.environ, _env_without_preset(), clear=True):
            at = self.AppTest.from_file(APP, default_timeout=120)
            at.run()
        self.assertFalse(at.exception)
        self.assertEqual(at.sidebar.checkbox[0].label, "Mock Mode (Fast Laptop Demo)")
        self.assertTrue(at.sidebar.checkbox[0].value)
        self.assertEqual(at.sidebar.selectbox[0].label, "Crop Context")
        self.assertEqual(at.sidebar.selectbox[0].value, "Cotton")
        self.assertTrue(any(w.value.startswith("MOCK OUTPUT") for w in at.warning))

    def _preset_run(self, env, query_params=None):
        with (
            patch.dict(os.environ, env, clear=True),
            patch(
                "app.components.pipeline.execute_agriagent_workflow", side_effect=_stopped_run
            ) as run,
        ):
            at = self.AppTest.from_file(APP, default_timeout=120)
            for key, value in (query_params or {}).items():
                at.query_params[key] = value
            at.run()
        return at, run

    def _assert_preset(self, at, run):
        self.assertFalse(at.exception)
        self.assertFalse(at.sidebar.checkbox[0].value)
        self.assertEqual(at.sidebar.selectbox[0].value, "Sugar Beet")
        self.assertEqual(run.call_args.kwargs["mock_mode"], False)
        self.assertEqual(run.call_args.kwargs["crop"], "Sugar Beet")

    def test_env_var_preset(self):
        at, run = self._preset_run({**_env_without_preset(), ui.DEMO_ENV_VAR: "1"})
        self._assert_preset(at, run)

    def test_query_param_preset(self):
        at, run = self._preset_run(_env_without_preset(), {"demo": "1"})
        self._assert_preset(at, run)


if __name__ == "__main__":
    unittest.main()
