terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = "project-03803aec-3f89-45cb-896" # Updated from your screenshot
  region  = "us-central1"
  zone    = "us-central1-a"
}

# 1. Create a Custom VPC Network with a unique name
resource "google_compute_network" "vpc_network" {
  name                    = "my-new-vpc" # <-- Changed name to avoid conflict
  auto_create_subnetworks = false
}

# 2. Create a Subnet within the new VPC
resource "google_compute_subnetwork" "subnet" {
  name          = "my-new-subnet" # <-- Changed name to match new VPC
  ip_cidr_range = "10.0.1.0/24"
  region        = "us-central1"
  network       = google_compute_network.vpc_network.id
}

# 3. Create the Virtual Machine Instance
resource "google_compute_instance" "vm_instance" {
  name         = "my-gcp-vm"
  machine_type = "e2-micro"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      size  = 20
    }
  }

  network_interface {
    network    = google_compute_network.vpc_network.id
    subnetwork = google_compute_subnetwork.subnet.id
    access_config {
      // Ephemeral public IP
    }
  }

  tags = ["web", "dev"]
}
