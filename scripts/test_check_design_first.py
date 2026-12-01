"""check_design_first.py kuralları: python3 -m unittest scripts/test_check_design_first.py"""

import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from check_design_first import evaluate  # noqa: E402

SCREEN = "web/salon-panel/src/features/customers/SendSmsModal.tsx"
REASON = "- [x] Tasarım: gerekmedi, çünkü kod tasarımdaki gelmedi satırına yaklaştı"


class DesignFirstTests(unittest.TestCase):
    def test_no_ui_change_passes(self):
        self.assertTrue(evaluate(["api/src/X.cs", "docs/a.md"], "")[0])

    def test_tests_and_e2e_are_not_ui(self):
        files = [
            "web/salon-panel/src/features/customers/services.test.tsx",
            "web/salon-panel/src/test/fake-api.ts",
            "web/salon-panel/e2e/onay.e2e.ts",
        ]
        self.assertTrue(evaluate(files, "")[0])

    def test_ui_without_design_fails(self):
        ok, message = evaluate([SCREEN], "")
        self.assertFalse(ok)
        self.assertIn(SCREEN, message)

    def test_ui_with_design_passes(self):
        self.assertTrue(evaluate([SCREEN, "design/ekranlar/salon-paneli/MusteriSms.png"], "")[0])

    def test_reason_passes(self):
        self.assertTrue(evaluate([SCREEN], f"## Nasıl doğrulandı\n{REASON}\n")[0])

    def test_unchecked_reason_fails(self):
        self.assertFalse(evaluate([SCREEN], REASON.replace("[x]", "[ ]"))[0])

    def test_template_placeholder_fails(self):
        body = "- [x] Tasarım: önce güncellendi (tuval + design/ekranlar/…) / gerekmedi, çünkü …"
        self.assertFalse(evaluate([SCREEN], body)[0])

    def test_flutter_and_shared_components_are_ui(self):
        for f in (
            "mobile/isletme/lib/features/today/presentation/today_empty.dart",
            "mobile/musteri/lib/shared/widgets/durum_desenleri.dart",
            "packages/omvila_ui/lib/errors/tr.dart",
            "packages/ui-web/src/panel/CodeStep.tsx",
            "web/platform-panel/src/shared/Card.module.css",
        ):
            self.assertFalse(evaluate([f], "")[0], f)

    def test_flutter_data_layer_is_not_ui(self):
        self.assertTrue(evaluate(["mobile/isletme/lib/features/today/data/today_repository.dart"], "")[0])


if __name__ == "__main__":
    unittest.main()
