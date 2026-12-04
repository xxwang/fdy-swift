import Foundation

// MARK: - Emoji检测与提取
public extension String {
    /// 判断字符串是否为单个视觉单元的 Emoji
    /// - Returns: 是否满足条件
    var nc_isSingleEmoji: Bool {
        return self.count == 1 && self.first?.nc_isEmoji == true
    }

    /// 判断字符串是否包含至少一个 Emoji 字符
    /// - Returns: 是否满足条件
    var nc_containsEmoji: Bool {
        return self.contains { $0.nc_isEmoji }
    }

    /// 判断字符串是否仅由`Emoji`字符组成（不含空格、标点等）
    /// - Returns: 是否满足条件
    var nc_containsOnlyEmoji: Bool {
        return !self.isEmpty && self.allSatisfy(\.nc_isEmoji)
    }

    /// 提取所有`Emoji`字符并拼接成新字符串
    /// - Returns: 处理后的字符串
    var nc_emojiString: String {
        return self.nc_emojis.map(String.init).joined()
    }

    /// 提取所有`Emoji`字符数组
    /// - Returns: 字符数组
    var nc_emojis: [Character] {
        return self.filter(\.nc_isEmoji)
    }

    /// 提取所有 `Emoji` 的底层 `Unicode` 标量
    /// - Returns: Unicode 标量数组
    var nc_emojiScalars: [UnicodeScalar] {
        return self.nc_emojis.flatMap(\.unicodeScalars)
    }
}
