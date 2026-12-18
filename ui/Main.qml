import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    width: 1440
    height: 900
    minimumWidth: 1080
    minimumHeight: 700
    visible: true
    title: "Ruang Belajar Adaptif"
    color: palette.window

    property string page: "home"
    property string notice: ""
    property int editingQuestionId: -1
    property var questions: appBridge.questions.filter(function(item) {
        return !appBridge.currentMaterial.id || item.material_id === appBridge.currentMaterial.id
    })

    palette.window: "#f5f6f8"
    palette.windowText: "#17191d"
    palette.base: "#ffffff"
    palette.text: "#17191d"
    palette.button: "#202226"
    palette.buttonText: "#ffffff"
    palette.highlight: "#24272c"
    palette.highlightedText: "#ffffff"

    Connections {
        target: appBridge
        function onNotification(message) { window.notice = message; noticeTimer.restart() }
    }
    Timer { id: noticeTimer; interval: 3000; onTriggered: window.notice = "" }

    component PrimaryButton: Button {
        id: control
        property bool quiet: false
        implicitHeight: 44
        leftPadding: 20
        rightPadding: 20
        font.pixelSize: 13
        font.weight: Font.DemiBold
        contentItem: Text {
            text: control.text
            font: control.font
            color: control.quiet ? "#282b30" : "#ffffff"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 9
            color: control.quiet ? "#ffffff" : (control.down ? "#08090a" : "#202226")
            border.color: control.quiet ? "#e2e4e8" : "#202226"
        }
    }

    component Surface: Rectangle {
        radius: 14
        color: "#ffffff"
        border.color: "#e7e9ed"
        border.width: 1
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: 252
            Layout.fillHeight: true
            color: "#ffffff"
            border.color: "#e8eaee"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 22
                anchors.topMargin: 25
                anchors.bottomMargin: 20
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 11
                    Rectangle {
                        width: 38; height: 38; radius: 11
                        color: "#202226"
                        Text { anchors.centerIn: parent; text: "R"; color: "#ffffff"; font.pixelSize: 18; font.weight: Font.Bold }
                    }
                    Column {
                        spacing: 3
                        Text { text: "RUANG BELAJAR"; color: "#202226"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.1 }
                        Text { text: "ADAPTIF"; color: "#9297a0"; font.pixelSize: 9; font.letterSpacing: 2.1 }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 24
                    Layout.bottomMargin: 25
                    height: 1
                    color: "#eceef1"
                }

                Text {
                    text: "WORKSPACE"
                    color: "#a0a5ad"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 1.4
                    Layout.bottomMargin: 12
                }

                Repeater {
                    model: [
                        { id: "home", label: "Beranda", icon: "home.svg" },
                        { id: "materials", label: "Materi belajar", icon: "materials.svg" },
                        { id: "progress", label: "Progres belajar", icon: "progress.svg" },
                        { id: "settings", label: "Pengaturan", icon: "settings.svg" }
                    ]
                    delegate: Item {
                        Layout.fillWidth: true
                        height: 47
                        Layout.bottomMargin: 5
                        Rectangle {
                            anchors.fill: parent
                            radius: 9
                            color: page === modelData.id ? "#f0f1f3" : "transparent"
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 13
                            anchors.rightMargin: 12
                            spacing: 13
                            Image {
                                source: "assets/" + modelData.icon
                                sourceSize.width: 19
                                sourceSize.height: 19
                                width: 19; height: 19
                                opacity: page === modelData.id ? 1 : 0.72
                            }
                            Text {
                                text: modelData.label
                                color: page === modelData.id ? "#202226" : "#626872"
                                font.pixelSize: 13
                                font.weight: page === modelData.id ? Font.DemiBold : Font.Normal
                                Layout.fillWidth: true
                            }
                            Rectangle {
                                visible: page === modelData.id
                                width: 4; height: 4; radius: 2
                                color: "#24272c"
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page = modelData.id
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Surface {
                    Layout.fillWidth: true
                    implicitHeight: 94
                    color: "#fafafa"
                    Column {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 7
                        Row {
                            spacing: 7
                            Rectangle { width: 7; height: 7; radius: 4; color: "#777d86"; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: "PENYIMPANAN LOKAL"; color: "#545a63"; font.pixelSize: 9; font.weight: Font.Bold; font.letterSpacing: 0.7 }
                        }
                        Text {
                            text: "Data belajar tersimpan di perangkat ini."
                            color: "#858b94"
                            font.pixelSize: 11
                            wrapMode: Text.WordWrap
                            width: parent.width
                        }
                    }
                }
                Text {
                    text: "RUANG BELAJAR ADAPTIF  ·  0.1.0"
                    color: "#b0b4bb"
                    font.pixelSize: 8
                    Layout.topMargin: 16
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                height: 68
                color: "#ffffff"
                border.color: "#e8eaee"
                border.width: 1
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 32
                    anchors.rightMargin: 32
                    Text {
                        text: page === "home" ? "Beranda" :
                              page === "materials" ? "Materi belajar" :
                              page === "lesson" ? "Detail materi" :
                              page === "quiz" ? "Evaluasi" :
                              page === "result" ? "Hasil belajar" :
                              page === "progress" ? "Progres belajar" : "Pengaturan"
                        color: "#202226"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        radius: 8
                        color: "#f7f8f9"
                        border.color: "#e8eaed"
                        height: 34
                        width: Math.min(statusText.implicitWidth + 31, 290)
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Rectangle {
                                width: 7; height: 7; radius: 4
                                color: appBridge.modelStatus.indexOf("aktif") >= 0 ? "#3f8b69" : "#a0a5ad"
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                id: statusText
                                text: appBridge.modelStatus
                                color: "#686e77"
                                font.pixelSize: 10
                            }
                        }
                    }
                }
            }

            ScrollView {
                id: contentScroll
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AsNeeded
                contentWidth: availableWidth

                Item {
                    width: contentScroll.availableWidth
                    implicitHeight: pageLoader.implicitHeight + 64

                    Loader {
                        id: pageLoader
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 34
                        anchors.rightMargin: 34
                        anchors.topMargin: 30
                        sourceComponent: page === "home" ? homePage :
                                         page === "materials" ? materialsPage :
                                         page === "lesson" ? lessonPage :
                                         page === "quiz" ? quizPage :
                                         page === "result" ? resultPage :
                                         page === "progress" ? progressPage : settingsPage
                    }
                }
            }
        }
    }

    Component {
        id: homePage
        ColumnLayout {
            width: pageLoader.width
            spacing: 24

            ColumnLayout {
                spacing: 5
                Text { text: "Selamat datang kembali"; color: "#202226"; font.pixelSize: 28; font.weight: Font.Bold }
                Text { text: "Lanjutkan perjalanan belajarmu dan lihat perkembangan kemampuanmu."; color: "#858b94"; font.pixelSize: 13 }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 226
                radius: 17
                color: "#202226"
                clip: true

                Rectangle {
                    width: 310; height: 310; radius: 155
                    x: parent.width - 250; y: -155
                    color: "#2c3036"
                    opacity: 0.75
                }
                Rectangle {
                    width: 190; height: 190; radius: 95
                    x: parent.width - 205; y: 75
                    color: "#343941"
                    opacity: 0.65
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 34
                    anchors.rightMargin: 34
                    spacing: 20
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 13
                        Text {
                            text: "RUANG UNTUK BERTUMBUH"
                            color: "#b9bec6"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                            font.letterSpacing: 1.7
                        }
                        Text {
                            text: "Pahami konsep.\nBangun kemampuan."
                            color: "#ffffff"
                            font.pixelSize: 30
                            font.weight: Font.DemiBold
                            lineHeight: 1.12
                        }
                        Text {
                            text: "Belajar dengan ritme yang sesuai dengan pemahamanmu."
                            color: "#c1c5cc"
                            font.pixelSize: 12
                        }
                        PrimaryButton {
                            text: "Jelajahi materi"
                            Layout.topMargin: 3
                            onClicked: page = "materials"
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        Layout.preferredWidth: 154
                        Layout.preferredHeight: 154
                        radius: 77
                        color: "#ffffff"
                        opacity: 0.06
                        border.color: "#ffffff"
                        border.width: 1
                        Column {
                            anchors.centerIn: parent
                            spacing: 5
                            Text { text: "LEARN"; color: "#ffffff"; font.pixelSize: 22; font.weight: Font.Bold; anchors.horizontalCenter: parent.horizontalCenter }
                            Text { text: "AT YOUR PACE"; color: "#d0d3d8"; font.pixelSize: 8; font.letterSpacing: 1.2; anchors.horizontalCenter: parent.horizontalCenter }
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 16
                rowSpacing: 12
                Repeater {
                    model: [
                        { label: "Materi tersedia", value: appBridge.materials.length, detail: "Topik pembelajaran" },
                        { label: "Kuis dikerjakan", value: appBridge.stats.attempts, detail: "Evaluasi tersimpan" },
                        { label: "Rata-rata nilai", value: appBridge.stats.average + "%", detail: "Dari seluruh percobaan" }
                    ]
                    delegate: Surface {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 112
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 7
                            Text { text: modelData.label; color: "#777e88"; font.pixelSize: 11 }
                            Text { text: modelData.value; color: "#202226"; font.pixelSize: 25; font.weight: Font.Bold }
                            Text { text: modelData.detail; color: "#a0a5ad"; font.pixelSize: 9 }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Lanjutkan pembelajaran"; color: "#202226"; font.pixelSize: 17; font.weight: Font.DemiBold }
                Item { Layout.fillWidth: true }
                Button {
                    text: "Lihat semua"
                    flat: true
                    font.pixelSize: 11
                    onClicked: page = "materials"
                }
            }

            Repeater {
                model: appBridge.materials.slice(0, 3)
                delegate: MaterialCard {
                    Layout.fillWidth: true
                    materialData: modelData
                    onSelected: {
                        appBridge.openMaterial(materialData.id)
                        page = "lesson"
                    }
                }
            }
        }
    }

    Component {
        id: materialsPage
        ColumnLayout {
            width: pageLoader.width
            spacing: 18
            ColumnLayout {
                spacing: 5
                Text { text: "Pustaka materi"; color: "#202226"; font.pixelSize: 26; font.weight: Font.Bold }
                Text { text: "Pilih topik dan pelajari sesuai kebutuhanmu."; color: "#858b94"; font.pixelSize: 13 }
            }
            Repeater {
                model: appBridge.materials
                delegate: MaterialCard {
                    Layout.fillWidth: true
                    materialData: modelData
                    onSelected: {
                        appBridge.openMaterial(materialData.id)
                        page = "lesson"
                    }
                }
            }
        }
    }

    Component {
        id: lessonPage
        ColumnLayout {
            width: pageLoader.width
            spacing: 20
            Text { text: "MATERI PEMBELAJARAN"; color: "#969ca5"; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 1.2 }
            Text { text: appBridge.currentMaterial.title || "Pilih materi"; color: "#202226"; font.pixelSize: 28; font.weight: Font.Bold; wrapMode: Text.WordWrap }
            Surface {
                Layout.fillWidth: true
                implicitHeight: lessonBody.implicitHeight + 56
                Text {
                    id: lessonBody
                    anchors.fill: parent
                    anchors.margins: 28
                    text: appBridge.currentMaterial.body || ""
                    color: "#454b54"
                    font.pixelSize: 14
                    lineHeight: 1.55
                    wrapMode: Text.WordWrap
                }
            }
            Rectangle {
                Layout.fillWidth: true
                radius: 9
                color: "#f8f5ec"
                border.color: "#eee5d1"
                implicitHeight: draftText.implicitHeight + 24
                Text {
                    id: draftText
                    anchors.fill: parent
                    anchors.margins: 12
                    text: "Materi ini masih berstatus draft. Verifikasi isi dan sumber sebelum digunakan sebagai materi final."
                    color: "#887344"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }
            }
            PrimaryButton { text: "Mulai evaluasi"; onClicked: page = "quiz" }
        }
    }

    Component {
        id: quizPage
        ColumnLayout {
            id: quiz
            width: pageLoader.width
            property var selected: Array(questions.length).fill(-1)
            spacing: 18
            ColumnLayout {
                spacing: 5
                Text { text: "Uji pemahamanmu"; color: "#202226"; font.pixelSize: 27; font.weight: Font.Bold }
                Text { text: "Pilih satu jawaban yang paling tepat pada setiap pertanyaan."; color: "#858b94"; font.pixelSize: 13 }
            }
            Repeater {
                model: questions
                delegate: Surface {
                    property int questionIndex: index
                    Layout.fillWidth: true
                    implicitHeight: questionLayout.implicitHeight + 34
                    ColumnLayout {
                        id: questionLayout
                        anchors.fill: parent
                        anchors.margins: 19
                        spacing: 11
                        Text {
                            text: "PERTANYAAN " + (questionIndex + 1)
                            color: "#969ca5"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                        }
                        Text {
                            text: modelData.question
                            color: "#282c32"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            wrapMode: Text.WordWrap
                        }
                        Repeater {
                            model: modelData.options
                            delegate: RadioButton {
                                required property int index
                                text: modelData
                                checked: quiz.selected[questionIndex] === index
                                onClicked: {
                                    var next = quiz.selected.slice()
                                    next[questionIndex] = index
                                    quiz.selected = next
                                }
                            }
                        }
                    }
                }
            }
            PrimaryButton {
                text: "Kirim jawaban"
                enabled: quiz.selected.length > 0 && quiz.selected.every(value => value >= 0)
                onClicked: {
                    appBridge.submitQuiz(appBridge.currentMaterial.id || 1, quiz.selected)
                    page = "result"
                }
            }
        }
    }

    Component {
        id: resultPage
        ColumnLayout {
            width: pageLoader.width
            spacing: 20
            Text { text: "Hasil evaluasi"; color: "#202226"; font.pixelSize: 27; font.weight: Font.Bold }
            Surface {
                Layout.fillWidth: true
                height: 176
                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: (appBridge.lastResult.score || 0) + "%"
                        color: "#202226"
                        font.pixelSize: 46
                        font.weight: Font.Bold
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text { text: "Nilai evaluasi"; color: "#858b94"; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
                }
            }
            Surface {
                Layout.fillWidth: true
                implicitHeight: recommendationColumn.implicitHeight + 42
                ColumnLayout {
                    id: recommendationColumn
                    anchors.fill: parent
                    anchors.margins: 21
                    spacing: 9
                    Text { text: "REKOMENDASI BELAJAR"; color: "#969ca5"; font.pixelSize: 9; font.weight: Font.Bold; font.letterSpacing: 1.2 }
                    Text { text: appBridge.lastResult.recommendation || "Belum ada rekomendasi"; color: "#202226"; font.pixelSize: 19; font.weight: Font.DemiBold }
                    Text { text: appBridge.lastResult.detail || ""; color: "#686e77"; font.pixelSize: 13; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                }
            }
            Surface {
                Layout.fillWidth: true
                implicitHeight: modelResultColumn.implicitHeight + 38
                ColumnLayout {
                    id: modelResultColumn
                    anchors.fill: parent
                    anchors.margins: 19
                    spacing: 8
                    Text { text: "HASIL MODEL MACHINE LEARNING"; color: "#969ca5"; font.pixelSize: 9; font.weight: Font.Bold; font.letterSpacing: 1.1 }
                    Text { text: appBridge.lastResult.predictionStatus || "Model belum dijalankan"; color: "#3f8b69"; font.pixelSize: 12; font.weight: Font.DemiBold }
                    Text { text: appBridge.lastResult.prediction || "Belum ada prediksi"; color: "#202226"; font.pixelSize: 17; font.weight: Font.DemiBold }
                    Text { text: "Kategori: " + (appBridge.lastResult.predictionLabel || "-"); color: "#777e88"; font.pixelSize: 11 }
                    Text {
                        text: "MODEL DEMO: dilatih menggunakan data sintetis untuk menguji integrasi. Prediksi ini bukan hasil penelitian atau model Tugas 4."
                        color: "#8a7040"
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }
            PrimaryButton { text: "Kembali ke materi"; quiet: true; onClicked: page = "materials" }
        }
    }

    Component {
        id: progressPage
        ColumnLayout {
            width: pageLoader.width
            spacing: 20
            Text { text: "Progres belajar"; color: "#202226"; font.pixelSize: 27; font.weight: Font.Bold }
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 16
                Surface {
                    Layout.fillWidth: true
                    height: 125
                    Column { anchors.fill: parent; anchors.margins: 20; spacing: 10
                        Text { text: "Kuis dikerjakan"; color: "#858b94"; font.pixelSize: 11 }
                        Text { text: appBridge.stats.attempts; color: "#202226"; font.pixelSize: 28; font.weight: Font.Bold }
                    }
                }
                Surface {
                    Layout.fillWidth: true
                    height: 125
                    Column { anchors.fill: parent; anchors.margins: 20; spacing: 10
                        Text { text: "Rata-rata nilai"; color: "#858b94"; font.pixelSize: 11 }
                        Text { text: appBridge.stats.average + "%"; color: "#202226"; font.pixelSize: 28; font.weight: Font.Bold }
                    }
                }
            }
            Text { text: "Riwayat evaluasi"; color: "#202226"; font.pixelSize: 17; font.weight: Font.DemiBold }
            Repeater {
                model: appBridge.attempts
                delegate: Surface {
                    Layout.fillWidth: true
                    implicitHeight: historyRow.implicitHeight + 28
                    RowLayout {
                        id: historyRow
                        anchors.fill: parent
                        anchors.margins: 14
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "Materi #" + modelData.material_id + "  /  " + (modelData.correct || 0) + " dari " + (modelData.total || 0) + " benar"; color: "#30343a"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            Text { text: modelData.created_at || "Waktu tidak tersedia"; color: "#858b94"; font.pixelSize: 10 }
                            Text { text: "Rekomendasi: " + ((modelData.prediction || {}).label || "Belum ada"); color: "#777e88"; font.pixelSize: 10 }
                        }
                        Text { text: Number(modelData.score).toFixed(1) + "%"; color: "#202226"; font.pixelSize: 20; font.weight: Font.Bold }
                    }
                }
            }
            Text {
                visible: appBridge.attempts.length === 0
                text: "Belum ada riwayat. Selesaikan kuis untuk mulai membangun progres belajar."
                color: "#858b94"; font.pixelSize: 12; wrapMode: Text.WordWrap
            }
        }
    }

    Component {
        id: settingsPage
        ColumnLayout {
            width: pageLoader.width
            spacing: 18
            Text { text: "Pengaturan"; color: "#202226"; font.pixelSize: 27; font.weight: Font.Bold }
            Surface {
                Layout.fillWidth: true
                implicitHeight: settingColumn.implicitHeight + 40
                ColumnLayout {
                    id: settingColumn
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10
                    Text { text: "Penyimpanan"; color: "#202226"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    Text { text: "Database SQLite lokal"; color: "#777e88"; font.pixelSize: 12 }
                    Rectangle { Layout.fillWidth: true; height: 1; color: "#eceef1"; Layout.topMargin: 6; Layout.bottomMargin: 6 }
                    Text { text: "Integrasi model AI"; color: "#202226"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    Text {
                        text: appBridge.modelStatus + ". Model yang aktif adalah model demo berbasis data sintetis, bukan model Tugas 4."
                        color: "#777e88"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    Switch {
                        text: "Gunakan model AI demo"
                        checked: appBridge.modelEnabled
                        onToggled: appBridge.setModelEnabled(checked)
                    }
                    PrimaryButton {
                        text: "Latih ulang model demo"
                        quiet: true
                        onClicked: appBridge.retrainDemoModel()
                    }
                    Text { text: "Jika dinonaktifkan, rekomendasi menggunakan aturan nilai yang transparan."; color: "#858b94"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    Rectangle { Layout.fillWidth: true; height: 1; color: "#eceef1"; Layout.topMargin: 8; Layout.bottomMargin: 8 }
                    Text { text: "Aturan penilaian"; color: "#202226"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Nilai minimum kelulusan"; color: "#777e88"; Layout.fillWidth: true; font.pixelSize: 12 }
                        SpinBox {
                            from: 0; to: 100; value: appBridge.passThreshold
                            onValueModified: appBridge.setPassThreshold(value)
                        }
                    }
                    Rectangle { Layout.fillWidth: true; height: 1; color: "#eceef1"; Layout.topMargin: 8; Layout.bottomMargin: 8 }
                    Text { text: "Kelola bank soal"; color: "#202226"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    TextField { id: questionInput; Layout.fillWidth: true; placeholderText: "Tulis pertanyaan baru" }
                    TextField { id: optionA; Layout.fillWidth: true; placeholderText: "Opsi jawaban A" }
                    TextField { id: optionB; Layout.fillWidth: true; placeholderText: "Opsi jawaban B" }
                    TextField { id: optionC; Layout.fillWidth: true; placeholderText: "Opsi jawaban C (opsional)" }
                    ComboBox { id: answerSelect; Layout.fillWidth: true; model: ["Jawaban benar: A", "Jawaban benar: B", "Jawaban benar: C"] }
                    TextField { id: explanationInput; Layout.fillWidth: true; placeholderText: "Pembahasan jawaban (opsional)" }
                    PrimaryButton {
                        text: editingQuestionId >= 0 ? "Simpan perubahan soal" : "Tambah soal"
                        onClicked: {
                            var options = [optionA.text, optionB.text]
                            if (optionC.text.trim().length > 0) options.push(optionC.text)
                            var saved = editingQuestionId >= 0
                                ? appBridge.updateQuestion(editingQuestionId, questionInput.text, options, answerSelect.currentIndex, explanationInput.text)
                                : appBridge.addQuestion(questionInput.text, options, answerSelect.currentIndex, explanationInput.text)
                            if (saved) {
                                editingQuestionId = -1
                                questionInput.text = ""; optionA.text = ""; optionB.text = ""; optionC.text = ""; explanationInput.text = ""
                                answerSelect.currentIndex = 0
                            }
                        }
                    }
                    Button {
                        visible: editingQuestionId >= 0
                        text: "Batal edit"
                        onClicked: {
                            editingQuestionId = -1
                            questionInput.text = ""; optionA.text = ""; optionB.text = ""; optionC.text = ""; explanationInput.text = ""
                            answerSelect.currentIndex = 0
                        }
                    }
                    Text { text: "Soal tersimpan: " + appBridge.questions.length; color: "#777e88"; font.pixelSize: 11 }
                    Repeater {
                        model: appBridge.questions
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: questionRow.implicitHeight + 18
                            radius: 8; color: "#f8f9fa"; border.color: "#e8eaee"
                            RowLayout {
                                id: questionRow
                                anchors.fill: parent; anchors.margins: 9
                                Text { text: modelData.question; color: "#343941"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                Button {
                                    text: "Edit"
                                    onClicked: {
                                        editingQuestionId = modelData.id
                                        questionInput.text = modelData.question
                                        optionA.text = modelData.options.length > 0 ? modelData.options[0] : ""
                                        optionB.text = modelData.options.length > 1 ? modelData.options[1] : ""
                                        optionC.text = modelData.options.length > 2 ? modelData.options[2] : ""
                                        answerSelect.currentIndex = modelData.answer
                                        explanationInput.text = modelData.explanation || ""
                                    }
                                }
                                Button { text: "Hapus"; onClicked: appBridge.deleteQuestion(modelData.id) }
                            }
                        }
                    }
                    Rectangle { Layout.fillWidth: true; height: 1; color: "#eceef1"; Layout.topMargin: 8; Layout.bottomMargin: 8 }
                    Text { text: "Progres dan riwayat"; color: "#202226"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    Text { text: appBridge.stats.attempts + " percobaan tersimpan. " + appBridge.stats.completed_materials + " materi sudah pernah dievaluasi."; color: "#777e88"; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    Button { text: "Reset seluruh riwayat belajar"; onClicked: resetDialog.open() }
                    Dialog {
                        id: resetDialog
                        title: "Reset progres belajar?"
                        modal: true
                        standardButtons: Dialog.Yes | Dialog.No
                        onAccepted: appBridge.resetProgress()
                        Text { text: "Semua nilai dan riwayat percobaan akan dihapus. Materi dan bank soal tetap tersimpan." }
                    }
                }
            }
        }
    }

    component MaterialCard: Surface {
        id: card
        property var materialData: ({})
        signal selected()
        implicitHeight: 104
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 20
            spacing: 16
            Rectangle {
                width: 46; height: 46; radius: 12
                color: "#f2f3f5"
                Image {
                    anchors.centerIn: parent
                    source: "assets/book-open.svg"
                    sourceSize.width: 21
                    sourceSize.height: 21
                    width: 21; height: 21
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6
                Text {
                    text: card.materialData.title || ""
                    color: "#25292f"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
                Text {
                    text: (card.materialData.category || "") + "   /   " + (card.materialData.duration || "")
                    color: "#858b94"
                    font.pixelSize: 11
                }
            }
            Rectangle {
                radius: 6
                color: "#f7f4eb"
                implicitWidth: draftBadge.implicitWidth + 16
                implicitHeight: 25
                Text {
                    id: draftBadge
                    anchors.centerIn: parent
                    text: card.materialData.status === "draft" ? "DRAFT" : "MATERI"
                    color: "#927b4b"
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }
            Image {
                source: "assets/chevron-right.svg"
                sourceSize.width: 17
                sourceSize.height: 17
                width: 17; height: 17
                opacity: 0.55
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: card.selected()
        }
    }

    Rectangle {
        visible: notice.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 22
        width: noticeLabel.implicitWidth + 38
        height: 44
        radius: 10
        color: "#24272c"
        z: 20
        Text {
            id: noticeLabel
            anchors.centerIn: parent
            text: notice
            color: "#ffffff"
            font.pixelSize: 12
        }
    }
}
