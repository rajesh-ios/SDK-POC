import Foundation

// MARK: - ResourceAttributes

public struct ResourceAttributes: Hashable, Sendable {
    public var serviceName: String
    public var serviceVersion: String?
    public var deploymentEnvironment: String?
    public var extra: [String: AttributeValue]

    public init(
        serviceName: String,
        serviceVersion: String? = nil,
        deploymentEnvironment: String? = nil,
        extra: [String: AttributeValue] = [:]
    ) {
        self.serviceName = serviceName
        self.serviceVersion = serviceVersion
        self.deploymentEnvironment = deploymentEnvironment
        self.extra = extra
    }
}
