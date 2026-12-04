import Foundation

// MARK: - 无返回值
public typealias NCAction = () -> Void
public typealias NCAction1<A> = (A) -> Void
public typealias NCAction2<A, B> = (A, B) -> Void
public typealias NCAction3<A, B, C> = (A, B, C) -> Void
public typealias NCAction4<A, B, C, D> = (A, B, C, D) -> Void
public typealias NCAction5<A, B, C, D, E> = (A, B, C, D, E) -> Void

// MARK: - 有返回值
public typealias NCFunc<R> = () -> R
public typealias NCFunc1<A, R> = (A) -> R
public typealias NCFunc2<A, B, R> = (A, B) -> R
public typealias NCFunc3<A, B, C, R> = (A, B, C) -> R
public typealias NCFunc4<A, B, C, D, R> = (A, B, C, D) -> R
public typealias NCFunc5<A, B, C, D, E, R> = (A, B, C, D, E) -> R
