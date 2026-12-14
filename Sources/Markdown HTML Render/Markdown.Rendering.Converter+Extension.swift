import CommonMark
import Renderer_Document

extension Markdown.Rendering.Converter {
    mutating func render(extension node: any CommonMark.Block.Extension) -> Actions {
        []
    }

    mutating func render(extension node: any CommonMark.Inline.Extension) -> Actions {
        []
    }
}
