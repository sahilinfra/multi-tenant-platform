output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Private API endpoint of the EKS cluster."
  value       = module.eks.cluster_endpoint
}

output "node_security_group_id" {
  description = "Shared security group attached to the EKS worker nodes."
  value       = module.eks.node_security_group_id
}