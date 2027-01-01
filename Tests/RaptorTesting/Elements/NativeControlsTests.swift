import Testing
@testable import Raptor

@Suite("Native controls")
struct NativeControlsTests {
    @Test func labelledDialogAndProgress() {
        withTestRenderingEnvironment {
            let actual = NativeHTML.dialog(titleID: "a&b", title: Text { "Upload" }) {
                NativeHTML.progress(labelledBy: "a&b").id("bar")
            }.id("upload")
            let expected = NativeHTML.dialog {
                Text { "Upload" }.id("a&amp;b")
                NativeHTML.progress().id("bar").aria(.labelledBy, "a&amp;b")
            }.id("upload").aria(.labelledBy, "a&amp;b")
            #expect(actual.render().string == expected.render().string)
        }
    }

    @Test func disclosureWithPickers() {
        withTestRenderingEnvironment {
            for selection in [NativeHTML.Selection.files, .directory] {
                let picker = NativeHTML.FilePicker(selection, id: "a&b")
                let actual = NativeHTML.disclosureMenu(summary: .init("Pick", id: "open")) {
                    picker.input
                    picker.label { "Select" }.class("item")
                }
                let expected = NativeHTML.details {
                    NativeHTML.summary { "Pick" }.id("open")
                    NativeHTML.filePicker(selection).id("a&amp;b")
                    NativeHTML.label(for: "a&b") { "Select" }.class("item")
                }
                #expect(actual.render().string == expected.render().string)
            }
        }
    }

    @Test func menuEscapesLabelsAndOwnsItsSummary() {
        withTestRenderingEnvironment {
            let trigger = NativeHTML.MenuSummary("A & B", className: "item", accessibilityLabel: "<title>")
            let menu = NativeHTML.disclosureMenu(summary: trigger) { "items" }
            let expected = NativeHTML.details {
                NativeHTML.summary { "A &amp; B" }.class("item").aria(.label, "&lt;title&gt;")
                "items"
            }
            #expect(menu.render().string == expected.render().string)
        }
    }

    @Test func tabSelectionAndFocus() {
        withTestRenderingEnvironment {
            let list = Tag("div").tabList(label: "A & B")
            let expectedList = Tag("div").attribute("role", "tablist").aria(.label, "A &amp; B")
            #expect(list.render().string == expectedList.render().string)
            for selected in [true, false] {
                let tab = NativeHTML.Tab(id: "t", panelID: "p", selected: selected)
                let button = Button("Tab")
                let expected = button.id("t").attribute("role", "tab").attribute("value", "a&amp;b")
                    .aria(.selected, String(selected)).aria(.controls, "p")
                    .attribute("tabindex", selected ? "0" : "-1")
                #expect(button.tab(tab, value: "a&b").render().string == expected.render().string)
                let panel = Tag("div").id("p").attribute("role", "tabpanel").aria(.labelledBy, "t")
                let markup = selected ? panel.render().string : panel.attribute("hidden").render().string
                #expect(Tag("div").tabPanel(tab).render().string == markup)
            }
        }
    }
}
