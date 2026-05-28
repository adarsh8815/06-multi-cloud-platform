terraform {
  required_providers {
    google = { source = "hashicorp/google", version = "~> 5.0" }
  }
}

resource "google_container_cluster" "main" {
  name     = "${var.project}-${var.env}-gke"
  location = var.region
  project  = var.project_id

  remove_default_node_pool = true
  initial_node_count       = 1
  min_master_version       = var.k8s_version

  network    = var.network_name
  subnetwork = var.subnet_name

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = var.env == "prod"
    master_ipv4_cidr_block  = var.master_cidr
  }

  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"
}

resource "google_container_node_pool" "apps" {
  name     = "apps"
  location = var.region
  cluster  = google_container_cluster.main.name
  project  = var.project_id

  autoscaling { min_node_count = var.min_nodes; max_node_count = var.max_nodes }
  management  { auto_repair = true; auto_upgrade = true }

  node_config {
    machine_type = var.machine_type
    disk_size_gb = 100
    disk_type    = "pd-ssd"
    spot         = var.env != "prod"
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    workload_metadata_config { mode = "GKE_METADATA" }
  }
}

variable "project"      { type = string }
variable "env"          { type = string }
variable "project_id"   { type = string }
variable "region"       { type = string; default = "us-central1" }
variable "network_name" { type = string }
variable "subnet_name"  { type = string }
variable "k8s_version"  { type = string; default = "1.29" }
variable "master_cidr"  { type = string; default = "172.16.0.0/28" }
variable "machine_type" { type = string; default = "e2-standard-4" }
variable "min_nodes"    { type = number; default = 1 }
variable "max_nodes"    { type = number; default = 10 }

output "cluster_name"     { value = google_container_cluster.main.name }
output "cluster_endpoint" { value = google_container_cluster.main.endpoint }
