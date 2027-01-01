public extension NativeHTML {
    /// Places a single title element first and names the dialog with it.
    static func dialog(
        titleID: String, title: some HTML, @HTMLBuilder content: () -> some HTML
    ) -> some HTML {
        dialog {
            title.id(escaped(titleID))
            content()
        }
        .aria(.labelledBy, escaped(titleID))
    }

    /// Starts indeterminate until the host supplies a value.
    static func progress(labelledBy titleID: String) -> some HTML {
        progress().aria(.labelledBy, escaped(titleID))
    }

    /// Keeps the input and its label independently styleable without a wrapper.
    struct FilePicker: Sendable {
        private let selection: Selection
        private let id: String

        public init(_ selection: Selection, id: String) {
            self.selection = selection
            self.id = id
        }

        public var input: some InlineContent {
            NativeHTML.filePicker(selection).id(NativeHTML.escaped(id))
        }

        public func label(@HTMLBuilder _ content: () -> some HTML) -> some HTML {
            NativeHTML.label(for: id, content)
        }
    }

    /// The visible title and accessible label are plain text.
    struct MenuSummary: Sendable {
        fileprivate let title: String
        fileprivate let id: String
        fileprivate let className: String
        fileprivate let accessibilityLabel: String?

        public init(_ title: String, id: String = "", className: String = "", accessibilityLabel: String? = nil) {
            self.title = title
            self.id = id
            self.className = className
            self.accessibilityLabel = accessibilityLabel
        }
    }

    /// Always place a native summary first so the disclosure works without scripts.
    static func disclosureMenu(
        summary trigger: MenuSummary, @HTMLBuilder items: () -> some HTML
    ) -> some HTML {
        details {
            summary { escaped(trigger.title) }
                .id(escaped(trigger.id))
                .class(escaped(trigger.className))
                .aria(.label, trigger.accessibilityLabel.map(escaped))
            items()
        }
    }

    /// Shared initial state for a tab and its associated panel.
    struct Tab: Sendable {
        fileprivate let id: String
        fileprivate let panelID: String
        fileprivate let selected: Bool

        public init(id: String, panelID: String, selected: Bool) {
            self.id = NativeHTML.escaped(id)
            self.panelID = NativeHTML.escaped(panelID)
            self.selected = selected
        }
    }
}

public extension HTML {
    func tabList(label: String) -> some HTML {
        attribute("role", "tablist").aria(.label, NativeHTML.escaped(label))
    }

    func tabPanel(_ tab: NativeHTML.Tab) -> some HTML {
        id(tab.panelID)
            .attribute("role", "tabpanel")
            .aria(.labelledBy, tab.id)
            .customAttribute(tab.selected ? nil : Attribute("hidden"))
    }
}

public extension Button {
    func tab(_ tab: NativeHTML.Tab, value: String? = nil) -> some InlineContent {
        let focus: TabFocus = tab.selected ? .automatic : .focusable
        return id(tab.id)
            .attribute("role", "tab")
            .customAttribute(value.map { Attribute(name: "value", value: NativeHTML.escaped($0)) })
            .aria(.selected, String(tab.selected))
            .aria(.controls, tab.panelID)
            .attribute(focus.htmlName, focus.value)
    }
}
