import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    width: 1280
    height: 820
    minimumWidth: 1024
    minimumHeight: 680
    visible: true
    title: "Ruang Belajar Adaptif"
    color: "#f3f4f6"

    property string page: "home"
    property string notice: ""
    property var questions: [
        { question: "Jaringan komputer adalah...", options: ["Kumpulan perangkat yang saling terhubung", "Satu perangkat tanpa koneksi", "Sistem operasi komputer"], answer: 0 },
        { question: "Perangkat yang meneruskan paket antarjaringan adalah...", options: ["Keyboard", "Router", "Monitor"], answer: 1 },
        { question: "Topologi yang menghubungkan perangkat ke satu titik pusat disebut...", options: ["Ring", "Bus", "Star"], answer: 2 }
    ]

    Connections {
        target: appBridge
        function onNotification(message) { window.notice = message; noticeTimer.restart() }
    }
    Timer { id: noticeTimer; interval: 3200; onTriggered: window.notice = "" }

    Rectangle { anchors.fill: parent; color: "#f3f4f6" }
    RowLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.preferredWidth: 236
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#e5e7eb"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 22
                RowLayout {
                    spacing: 10
                    Rectangle { width: 34; height: 34; radius: 10; color: "#171717"
                        Text { anchors.centerIn: parent; text: "R"; color: "white"; font.pixelSize: 17; font.bold: true }
                    }
                    Column {
                        Text { text: "RUANG BELAJAR"; font.pixelSize: 12; font.bold: true; color: "#171717"; font.letterSpacing: 1 }
                        Text { text: "ADAPTIF"; font.pixelSize: 10; color: "#737373"; font.letterSpacing: 2 }
                    }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#eeeeee" }
                Text { text: "MENU UTAMA"; color: "#9ca3af"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
                Repeater {
                    model: [{id:"home",label:"Beranda",glyph:"⌂"},{id:"materials",label:"Materi belajar",glyph:"▤"},{id:"progress",label:"Progres belajar",glyph:"◷"},{id:"settings",label:"Pengaturan",glyph:"⚙"}]
                    delegate: Item {
                        Layout.fillWidth: true; height: 44
                        Rectangle { anchors.fill: parent; radius: 9; color: page === modelData.id ? "#f0f0f0" : "transparent" }
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; spacing: 12
                            Image { source: "assets/" + modelData.id + ".svg"; sourceSize.width: 18; sourceSize.height: 18; width: 18; height: 18 }
                            Text { text: modelData.label; color: "#262626"; font.pixelSize: 13; font.weight: page === modelData.id ? Font.DemiBold : Font.Normal }
                        }
                        MouseArea { anchors.fill: parent; onClicked: page = modelData.id }
                    }
                }
                Item { Layout.fillHeight: true }
                Rectangle {
                    Layout.fillWidth: true; radius: 12; color: "#f7f7f7"; border.color: "#e8e8e8"; height: 86
                    Column { anchors.fill: parent; anchors.margins: 12; spacing: 5
                        Text { text: "MODE LOKAL"; font.pixelSize: 10; font.bold: true; color: "#525252" }
                        Text { text: "Data tersimpan di perangkat ini."; font.pixelSize: 11; color: "#737373"; wrapMode: Text.WordWrap }
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            Rectangle {
                Layout.fillWidth: true; height: 64; color: "#ffffff"; border.color: "#e5e7eb"
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 30; anchors.rightMargin: 30
                    Text { text: page === "home" ? "Beranda" : page === "materials" ? "Materi belajar" : page === "progress" ? "Progres belajar" : page === "lesson" ? "Detail materi" : page === "quiz" ? "Evaluasi" : page === "result" ? "Hasil belajar" : "Pengaturan"; font.pixelSize: 17; font.bold: true; color: "#171717" }
                    Item { Layout.fillWidth: true }
                    Rectangle { radius: 12; color: "#f5f5f5"; border.color: "#e5e5e5"; width: 205; height: 34
                        Row { anchors.centerIn: parent; spacing: 7
                            Rectangle { width: 7; height: 7; radius: 4; color: appBridge.modelStatus.indexOf("tersedia") >= 0 ? "#16a34a" : "#a3a3a3"; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: appBridge.modelStatus; color: "#525252"; font.pixelSize: 10 }
                        }
                    }
                }
            }
            ScrollView {
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                ColumnLayout {
                    width: parent.width
                    spacing: 22
                    anchors.margins: 30
                    Item { height: 1 }
                    Loader {
                        Layout.fillWidth: true
                        sourceComponent: page === "home" ? homePage : page === "materials" ? materialsPage : page === "lesson" ? lessonPage : page === "quiz" ? quizPage : page === "result" ? resultPage : page === "progress" ? progressPage : settingsPage
                    }
                    Item { height: 20 }
                }
            }
        }
    }

    Component {
        id: homePage
        ColumnLayout {
            spacing: 22
            Column {
                spacing: 6
                Text { text: "Selamat datang kembali"; color: "#171717"; font.pixelSize: 27; font.bold: true }
                Text { text: "Belajar sesuai kebutuhan dan pantau perkembanganmu."; color: "#737373"; font.pixelSize: 13 }
            }
            Rectangle {
                Layout.fillWidth: true; radius: 16; color: "#202020"; height: 184
                RowLayout {
                    anchors.fill: parent; anchors.margins: 28
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 12
                        Text { text: "PEMBELAJARAN ADAPTIF"; color: "#bdbdbd"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5 }
                        Text { text: "Pahami konsep.\nBangun kemampuan."; color: "white"; font.pixelSize: 27; font.bold: true; lineHeight: 1.1 }
                        Text { text: "Mulai dari materi, lalu ukur pemahamanmu melalui kuis."; color: "#c4c4c4"; font.pixelSize: 12 }
                    }
                    Button { text: "Mulai belajar"; onClicked: page = "materials" }
                }
            }
            GridLayout {
                Layout.fillWidth: true; columns: 3; columnSpacing: 14
                Repeater {
                    model: [{label:"Materi tersedia",value:appBridge.materials.length},{label:"Kuis dikerjakan",value:appBridge.stats.attempts},{label:"Rata-rata nilai",value:appBridge.stats.average + "%"}]
                    delegate: Rectangle {
                        Layout.fillWidth: true; height: 96; radius: 13; color: "#ffffff"; border.color: "#e5e7eb"
                        Column { anchors.fill: parent; anchors.margins: 17; spacing: 8
                            Text { text: modelData.label; color: "#737373"; font.pixelSize: 11 }
                            Text { text: modelData.value; color: "#171717"; font.pixelSize: 23; font.bold: true }
                        }
                    }
                }
            }
            RowLayout {
                Text { text: "Lanjutkan pembelajaran"; font.pixelSize: 17; font.bold: true; color: "#171717" }
                Item { Layout.fillWidth: true }
                Button { text: "Lihat semua"; flat: true; onClicked: page = "materials" }
            }
            Repeater {
                model: appBridge.materials.slice(0, 2)
                delegate: MaterialCard { Layout.fillWidth: true; materialData: modelData; onSelected: { appBridge.openMaterial(materialData.id); page = "lesson" } }
            }
        }
    }
    Component {
        id: materialsPage
        ColumnLayout {
            spacing: 16
            Text { text: "Pilih materi yang ingin kamu pelajari."; color: "#737373"; font.pixelSize: 13 }
            Repeater {
                model: appBridge.materials
                delegate: MaterialCard { Layout.fillWidth: true; materialData: modelData; onSelected: { appBridge.openMaterial(materialData.id); page = "lesson" } }
            }
        }
    }
    Component {
        id: lessonPage
        ColumnLayout {
            spacing: 18
            Text { text: appBridge.currentMaterial.category || ""; color: "#737373"; font.pixelSize: 12 }
            Text { text: appBridge.currentMaterial.title || "Pilih materi"; color: "#171717"; font.pixelSize: 26; font.bold: true; wrapMode: Text.WordWrap }
            Rectangle {
                Layout.fillWidth: true; radius: 14; color: "#ffffff"; border.color: "#e5e7eb"; implicitHeight: body.implicitHeight + 48
                Text { id: body; anchors.fill: parent; anchors.margins: 24; text: appBridge.currentMaterial.body || ""; color: "#404040"; font.pixelSize: 14; lineHeight: 1.5; wrapMode: Text.WordWrap }
            }
            Text { text: "Konten awal berstatus draft. Verifikasi isi dan sumber sebelum digunakan sebagai materi final."; color: "#8a6b27"; font.pixelSize: 11; wrapMode: Text.WordWrap }
            Button { text: "Kerjakan kuis"; onClicked: page = "quiz" }
        }
    }
    Component {
        id: quizPage
        ColumnLayout {
            id: quiz
            property var selected: [-1, -1, -1]
            spacing: 18
            Text { text: "Evaluasi pemahaman"; font.pixelSize: 25; font.bold: true; color: "#171717" }
            Text { text: "Jawab tiga pertanyaan berikut. Hasil akan tersimpan secara lokal."; color: "#737373"; font.pixelSize: 12 }
            Repeater {
                model: questions
                delegate: Rectangle {
                    Layout.fillWidth: true; radius: 13; color: "white"; border.color: "#e5e7eb"; implicitHeight: questionColumn.implicitHeight + 32
                    ColumnLayout {
                        id: questionColumn; anchors.fill: parent; anchors.margins: 16; spacing: 10
                        Text { text: (index + 1) + ". " + modelData.question; color: "#262626"; font.pixelSize: 14; font.bold: true; wrapMode: Text.WordWrap }
                        Repeater {
                            model: modelData.options
                            delegate: RadioButton {
                                required property int index
                                text: modelData
                                checked: quiz.selected[parent.parent.parent.index] === index
                                onClicked: { var a = quiz.selected.slice(); a[parent.parent.parent.index] = index; quiz.selected = a }
                            }
                        }
                    }
                }
            }
            Button {
                text: "Kirim jawaban"
                enabled: quiz.selected.every(v => v >= 0)
                onClicked: { appBridge.submitQuiz(appBridge.currentMaterial.id || 1, quiz.selected); page = "result" }
            }
        }
    }
    Component {
        id: resultPage
        ColumnLayout {
            spacing: 18
            Text { text: "Hasil evaluasi"; color: "#171717"; font.pixelSize: 25; font.bold: true }
            Rectangle {
                Layout.fillWidth: true; radius: 16; color: "#ffffff"; border.color: "#e5e7eb"; height: 154
                Column { anchors.centerIn: parent; spacing: 6
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: (appBridge.lastResult.score || 0) + "%"; color: "#171717"; font.pixelSize: 42; font.bold: true }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Nilai kuis"; color: "#737373"; font.pixelSize: 12 }
                }
            }
            Rectangle {
                Layout.fillWidth: true; radius: 14; color: "#ffffff"; border.color: "#e5e7eb"; implicitHeight: recommendation.implicitHeight + 42
                Column { id: recommendation; anchors.fill: parent; anchors.margins: 20; spacing: 9
                    Text { text: "REKOMENDASI BELAJAR"; color: "#737373"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
                    Text { text: appBridge.lastResult.recommendation || "Belum ada rekomendasi"; color: "#171717"; font.pixelSize: 19; font.bold: true }
                    Text { text: appBridge.lastResult.detail || ""; color: "#525252"; font.pixelSize: 13; wrapMode: Text.WordWrap }
                }
            }
            Text { text: appBridge.lastResult.predictionStatus || "Model belum dijalankan"; color: "#737373"; font.pixelSize: 12 }
            Text { text: "Rekomendasi di atas menggunakan aturan pembelajaran transparan berdasarkan nilai kuis. Ini bukan prediksi model Tugas 4."; color: "#8a6b27"; font.pixelSize: 11; wrapMode: Text.WordWrap }
            RowLayout {
                Button { text: "Ulangi kuis"; onClicked: page = "quiz" }
                Button { text: "Materi lainnya"; onClicked: page = "materials"; flat: true }
            }
        }
    }
    Component {
        id: progressPage
        ColumnLayout {
            spacing: 18
            Text { text: "Ringkasan aktivitas"; color: "#171717"; font.pixelSize: 25; font.bold: true }
            Text { text: "Total evaluasi: " + appBridge.stats.attempts; color: "#525252"; font.pixelSize: 14 }
            Text { text: "Rata-rata nilai: " + appBridge.stats.average + "%"; color: "#525252"; font.pixelSize: 14 }
            Text { text: "Riwayat nilai disimpan dalam database SQLite lokal."; color: "#737373"; font.pixelSize: 12 }
        }
    }
    Component {
        id: settingsPage
        ColumnLayout {
            spacing: 15
            Text { text: "Pengaturan aplikasi"; color: "#171717"; font.pixelSize: 25; font.bold: true }
            Text { text: "Penyimpanan: SQLite lokal"; color: "#525252"; font.pixelSize: 13 }
            Text { text: "Status model: " + appBridge.modelStatus; color: "#525252"; font.pixelSize: 13 }
            Text { text: "Untuk mengaktifkan prediksi, letakkan artefak model Tugas 4 yang kompatibel di models/tugas4_model.joblib dan lengkapi adapter fitur sesuai dokumentasi model."; color: "#737373"; font.pixelSize: 12; wrapMode: Text.WordWrap }
        }
    }

    component MaterialCard: Rectangle {
        id: card
        property var materialData: ({})
        signal selected()
        radius: 13; color: "#ffffff"; border.color: "#e5e7eb"; implicitHeight: 100
        RowLayout {
            anchors.fill: parent; anchors.margins: 17; spacing: 15
            Rectangle { width: 42; height: 42; radius: 11; color: "#f1f1f1"
                Image { anchors.centerIn: parent; source: "assets/book-open.svg"; sourceSize.width: 20; sourceSize.height: 20; width: 20; height: 20 }
            }
            ColumnLayout { Layout.fillWidth: true; spacing: 5
                Text { text: card.materialData.title || ""; color: "#171717"; font.pixelSize: 14; font.bold: true }
                Text { text: (card.materialData.category || "") + "  ·  " + (card.materialData.duration || ""); color: "#737373"; font.pixelSize: 11 }
            }
            Text { text: card.materialData.status === "draft" ? "DRAFT" : "MATERI"; color: "#8a6b27"; font.pixelSize: 9; font.bold: true }
            Text { text: "›"; color: "#737373"; font.pixelSize: 22 }
        }
        MouseArea { anchors.fill: parent; onClicked: card.selected() }
    }
    Rectangle {
        visible: notice.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 22
        width: noticeLabel.implicitWidth + 36; height: 42; radius: 12
        color: "#242424"; z: 10
        Text { id: noticeLabel; anchors.centerIn: parent; text: notice; color: "white"; font.pixelSize: 12 }
    }
}
