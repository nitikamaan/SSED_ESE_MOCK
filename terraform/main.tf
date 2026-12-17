
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine"
}

# 1. Create Docker network
resource "docker_network" "app_network" {
  name = "terraform-taskflow-network"
}

# 2. Frontend image
resource "docker_image" "frontend" {
  name         = "localhost:5000/ssed-frontend:1.0.0"
  keep_locally = true
}

# 3. Backend image
resource "docker_image" "backend" {
  name         = "localhost:5000/ssed-backend:1.0.0"
  keep_locally = true
}

# 4. PostgreSQL database
resource "docker_container" "postgres" {
  name  = "terraform-postgres"
  image = "postgres:16-alpine"

  env = [
    "POSTGRES_DB=taskflow",
    "POSTGRES_USER=taskflow_user",
    "POSTGRES_PASSWORD=change_this_db_password"
  ]

  networks_advanced {
    name = docker_network.app_network.name
  }

  restart = "unless-stopped"

  labels {
    label = "project"
    value = "TaskFlow"
  }

  labels {
    label = "lab"
    value = "Lab3"
  }
}

# 5. Redis service
resource "docker_container" "redis" {
  name  = "terraform-redis"
  image = "redis:7-alpine"

  networks_advanced {
    name = docker_network.app_network.name
  }

  restart = "unless-stopped"

  labels {
    label = "project"
    value = "TaskFlow"
  }

  labels {
    label = "lab"
    value = "Lab3"
  }
}

# 6. Backend container
resource "docker_container" "backend" {
  name  = "terraform-backend"
  image = docker_image.backend.image_id

  env = [
    "DATABASE_URL=postgresql://taskflow_user:change_this_db_password@terraform-postgres:5432/taskflow",
    "REDIS_URL=redis://terraform-redis:6379",
    "JWT_SECRET=replace_with_a_long_random_secret",
    "PORT=3000"
  ]

  networks_advanced {
    name = docker_network.app_network.name
  }

  restart = "unless-stopped"

  labels {
    label = "project"
    value = "TaskFlow"
  }

  labels {
    label = "lab"
    value = "Lab3"
  }

  depends_on = [
    docker_container.postgres,
    docker_container.redis
  ]
}

# 7. Frontend container
resource "docker_container" "frontend" {
  name  = "terraform-frontend"
  image = docker_image.frontend.image_id

  ports {
    internal = 80
    external = 8088
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  restart = "unless-stopped"

  labels {
    label = "project"
    value = "TaskFlow"
  }

  labels {
    label = "lab"
    value = "Lab3"
  }

  depends_on = [
    docker_container.backend
  ]
}
