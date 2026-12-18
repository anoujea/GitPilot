# -*- coding: utf-8 -*-
import io
import sys
import traceback
import contextlib
from pathlib import Path

from kivy.app import App
from kivy.metrics import dp
from kivy.core.window import Window
from kivy.utils import get_color_from_hex
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.button import Button
from kivy.uix.label import Label
from kivy.uix.textinput import TextInput
from kivy.uix.popup import Popup
from kivy.uix.filechooser import FileChooserListView

DEFAULT_CODE = '''# 欢迎使用 Python 编辑器
# 输入 Python 代码，然后点击“运行”

name = "Python"
print("Hello,", name)

for i in range(1, 6):
    print("第", i, "次运行")
'''

BG = "#0B1120"
PANEL = "#111827"
TEXT = "#E5E7EB"
BLUE = "#2563EB"
MUTED = "#9CA3AF"

class PythonEditorApp(App):
    title = "Python编辑器"

    def build(self):
        self.current_path = None
        self.base_dir = Path(self.user_data_dir) / "scripts"
        self.base_dir.mkdir(parents=True, exist_ok=True)

        page = BoxLayout(orientation="vertical", padding=dp(8), spacing=dp(6))
        header = BoxLayout(size_hint_y=None, height=dp(42))
        title = Label(text="[b]Python 编辑器[/b]", markup=True, font_size=dp(20),
                      color=get_color_from_hex(TEXT), halign="left")
        title.bind(size=lambda w, s: setattr(w, "text_size", s))
        header.add_widget(title)
        page.add_widget(header)

        tools = BoxLayout(size_hint_y=None, height=dp(44), spacing=dp(5))
        self.add_button(tools, "▶ 运行", self.run_code, BLUE)
        self.add_button(tools, "新建", self.new_file)
        self.add_button(tools, "打开", self.open_dialog)
        self.add_button(tools, "保存", self.save_dialog)
        page.add_widget(tools)

        self.editor = TextInput(
            text=DEFAULT_CODE, multiline=True, size_hint_y=0.66,
            font_size=dp(15), font_name="RobotoMono",
            background_color=get_color_from_hex(PANEL),
            foreground_color=get_color_from_hex(TEXT),
            cursor_color=get_color_from_hex("#60A5FA"),
            selection_color=get_color_from_hex("#1D4ED8"),
            padding=[dp(10), dp(10), dp(10), dp(10)],
            auto_indent=True
        )
        page.add_widget(self.editor)

        output_header = BoxLayout(size_hint_y=None, height=dp(30))
        label = Label(text="控制台输出 / 错误信息", color=get_color_from_hex("#93C5FD"),
                      halign="left", font_size=dp(13))
        label.bind(size=lambda w, s: setattr(w, "text_size", s))
        output_header.add_widget(label)
        page.add_widget(output_header)

        self.output = TextInput(
            text="运行结果会显示在这里。", readonly=True, multiline=True,
            size_hint_y=0.30, font_size=dp(13), font_name="RobotoMono",
            background_color=get_color_from_hex("#030712"),
            foreground_color=get_color_from_hex("#D1D5DB"),
            padding=[dp(10), dp(8), dp(10), dp(8)]
        )
        page.add_widget(self.output)

        self.status = Label(text="Python 3 · 本地执行环境", size_hint_y=None,
                            height=dp(24), color=get_color_from_hex(MUTED),
                            font_size=dp(11), halign="left")
        self.status.bind(size=lambda w, s: setattr(w, "text_size", s))
        page.add_widget(self.status)
        return page

    def add_button(self, parent, text, callback, color="#374151"):
        button = Button(text=text, font_size=dp(13), color=(1, 1, 1, 1),
                        background_normal="", background_color=get_color_from_hex(color))
        button.bind(on_release=lambda *_: callback())
        parent.add_widget(button)

    def run_code(self):
        source = self.editor.text
        buffer = io.StringIO()
        namespace = {"__name__": "__main__"}
        try:
            compiled = compile(source, self.current_path.name if self.current_path else "<编辑器>", "exec")
            with contextlib.redirect_stdout(buffer), contextlib.redirect_stderr(buffer):
                exec(compiled, namespace, namespace)
            result = buffer.getvalue()
            self.output.text = result if result else "程序运行完成（没有输出）。"
            self.status.text = "运行成功"
        except BaseException:
            details = traceback.format_exc()
            self.output.text = details
            self.status.text = "运行出错 · 请查看 Traceback 和行号"

    def new_file(self):
        self.current_path = None
        self.editor.text = ""
        self.output.text = "新建文件。"
        self.status.text = "未命名文件"

    def save_dialog(self):
        chooser = FileChooserListView(path=str(self.base_dir), filters=["*.py"])
        name_input = TextInput(text=self.current_path.name if self.current_path else "main.py",
                               size_hint_y=None, height=dp(42), multiline=False)
        content = BoxLayout(orientation="vertical", spacing=dp(6), padding=dp(8))
        content.add_widget(chooser)
        content.add_widget(name_input)
        actions = BoxLayout(size_hint_y=None, height=dp(42), spacing=dp(6))
        popup = Popup(title="保存 Python 文件", content=content, size_hint=(0.94, 0.88))
        def save(*_):
            filename = name_input.text.strip()
            if not filename:
                return
            if not filename.endswith(".py"):
                filename += ".py"
            path = Path(chooser.path) / filename
            try:
                path.write_text(self.editor.text, encoding="utf-8")
                self.current_path = path
                self.status.text = "已保存：" + path.name
                popup.dismiss()
            except Exception as exc:
                self.output.text = "保存失败： " + str(exc)
        actions.add_widget(Button(text="取消", on_release=popup.dismiss))
        actions.add_widget(Button(text="保存", background_color=get_color_from_hex(BLUE), on_release=save))
        content.add_widget(actions)
        popup.open()

    def open_dialog(self):
        chooser = FileChooserListView(path=str(self.base_dir), filters=["*.py"])
        content = BoxLayout(orientation="vertical", spacing=dp(6), padding=dp(8))
        content.add_widget(chooser)
        actions = BoxLayout(size_hint_y=None, height=dp(42), spacing=dp(6))
        popup = Popup(title="打开 Python 文件", content=content, size_hint=(0.94, 0.88))
        def open_selected(*_):
            if not chooser.selection:
                return
            path = Path(chooser.selection[0])
            try:
                self.editor.text = path.read_text(encoding="utf-8")
                self.current_path = path
                self.status.text = "已打开：" + path.name
                popup.dismiss()
            except Exception as exc:
                self.output.text = "打开失败： " + str(exc)
        actions.add_widget(Button(text="取消", on_release=popup.dismiss))
        actions.add_widget(Button(text="打开", background_color=get_color_from_hex(BLUE), on_release=open_selected))
        content.add_widget(actions)
        popup.open()

if __name__ == "__main__":
    PythonEditorApp().run()
