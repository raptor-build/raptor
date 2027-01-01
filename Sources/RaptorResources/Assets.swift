import RaptorCore

/// Static resources for hosts that supply their own routes.
public enum RaptorAssets {
    public static let bundle = Bundle.module

    /// Generate the CSS for a site's themes without discovering posts or writing files.
    public static func themeCSS(for site: some RenderableSite) async -> String {
        let generator = CSSGenerator(site: site, buildContext: BuildContext())
        return await generator.generateSiteCSS()
    }
}

/// The package resource bundle used by published sites.
public var bundle: Bundle { RaptorAssets.bundle }
