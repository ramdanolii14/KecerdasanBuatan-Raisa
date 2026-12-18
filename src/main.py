import sys
from pathlib import Path
from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication, QFont
from PySide6.QtQml import QQmlApplicationEngine
from src.services.bridge import AppBridge

ROOT = Path(__file__).resolve().parents[1]

def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("Ruang Belajar Adaptif")
    app.setOrganizationName("Raisa Project")
    app.setFont(QFont("Inter", 10))
    engine = QQmlApplicationEngine()
    bridge = AppBridge()
    engine.rootContext().setContextProperty("appBridge", bridge)
    engine.load(QUrl.fromLocalFile(str(ROOT / "ui" / "Main.qml")))
    if not engine.rootObjects():
        return 1
    return app.exec()

if __name__ == "__main__":
    raise SystemExit(main())
