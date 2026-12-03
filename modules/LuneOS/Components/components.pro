TEMPLATE = subdirs

SUBDIRS += plugin

uri = LuneOS.Components
installPath = $$[QT_INSTALL_QML]/$$replace(uri, \\., /)

QML_FILES = ActionSheet.qml \
            AlertDialog.qml \
            AppMenuButton.qml \
            ArtworkImage.qml \
            AuthenticationDialog.qml \
            CertDialog.qml \
            ClippedImage.qml \
            ConfirmDialog.qml \
            DialogButton.qml \
            DialogCheckBox.qml \
            DialogLineInput.qml \
            Dialog.qml \
            FastScroller.qml \
            FilePicker.qml \
            IconListRow.qml \
            ItemSelector.qml \
            KeyboardInset.qml \
            MarqueeText.qml \
            ListDelegateSeparator.qml \
            Page.qml \
            PageStackWindow.qml \
            PasswordRevealToggle.qml \
            PlaceholderImage.qml \
            ProgressDashboard.qml \
            PrintDialog.qml \
            PromptDialog.qml \
            ProxyAuthenticationDialog.qml \
            SectionDivider.qml \
            SelectionHandle.qml \
            SpriteIcon.qml \
            Toast.qml \
            Tweak.qml \
            UserAgent.qml \
            ZoomableImage.qml

JS_FILES =  js/AppFiles.js \
            js/ArtworkScale.js \
            js/FileLists.js \
            js/MultiSelect.js \
            js/ua-overrides.js

RESOURCE_FILES = images/button-up-center.png images/button-up-left.png images/button-up-right.png \
                 images/input-default-focus-center.png images/input-default-focus-left.png images/input-default-focus-right.png \
                 images/checkbox-checked.png images/checkbox-unchecked.png \
                 images/dialog-center-bottom.png images/dialog-center-middle.png images/dialog-center-top.png \
                 images/dialog-left-bottom.png images/dialog-left-middle.png images/dialog-left-top.png \
                 images/dialog-right-bottom.png images/dialog-right-middle.png images/dialog-right-top.png \
                 images/icon-file.png images/icon-folder.png images/icon-warning.png \
                 images/dialog-group-unlabeled.png images/picker-pill.png images/picker-pill-downstate.png \
                 images/print-warning.png \
                 images/selection-handle.svg

QMLDIR_FILE = qmldir

OTHER_FILES += $$QML_FILES $$JS_FILES $$QMLDIR_FILE $$RESOURCE_FILES

qmldir_file.path = $$installPath
qmldir_file.files = $$QMLDIR_FILE
qml_files.path = $$installPath
qml_files.files = $$QML_FILES
js_files.path = $$installPath/js
js_files.files = $$JS_FILES
resources_files.path = $$installPath/images
resources_files.files = $$RESOURCE_FILES

INSTALLS += qmldir_file qml_files js_files resources_files
