defmodule DreamapiWeb.HomeLive do
  use DreamapiWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    curl_snippet = """
    # Download a model
    curl -L -o model.zip \\
      https://dreambees.art/api/models/stable-diffusion-v1.5/1.0.0/download
    
    # Or download a specific file
    curl -L -o model.safetensors \\
      https://dreambees.art/api/models/download/stable-diffusion-v1.5.safetensors
    
    # Get model information
    curl https://dreambees.art/api/models/files/model.safetensors/info
    """

    {:ok, assign(socket, curl_snippet: curl_snippet)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <!-- Navigation -->
    <nav class="sticky top-0 z-50 bg-base-100/80 backdrop-blur-custom border-b border-base-300">
      <div class="mx-auto max-w-7xl px-6 py-4">
        <div class="flex items-center justify-between">
          <.link navigate={~p"/"} class="flex items-center gap-3 hover:opacity-80 transition-opacity">
            <span class="inline-flex items-center justify-center size-8 rounded-full bg-gradient-to-r from-yellow-400 to-amber-500 text-white text-sm font-bold animate-float">🐝</span>
            <span class="text-xl font-bold bg-gradient-to-r from-yellow-500 to-amber-500 bg-clip-text text-transparent">Dream Bees Art</span>
          </.link>
          
          <!-- Desktop Navigation -->
          <div class="hidden md:flex items-center gap-6">
            <.link navigate={~p"/#features"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Features
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/models"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Models
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/models/ranking"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Rankings
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/#docs"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Documentation
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
            <.link navigate={~p"/#pricing"} class="text-base-content/70 hover:text-base-content transition-colors relative group">
              Pricing
              <span class="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-yellow-500 to-amber-500 group-hover:w-full transition-all duration-300"></span>
            </.link>
          </div>
          
          <!-- Desktop CTA Buttons -->
          <div class="hidden md:flex items-center gap-3">
            <.button navigate={~p"/playground"} class="btn-enhanced h-10 px-4 flex items-center justify-center">Playground</.button>
            <.button navigate={~p"/models"} variant="primary" class="btn-enhanced h-10 px-4 flex items-center justify-center">Get Started</.button>
          </div>
          
          <!-- Mobile Menu Button -->
          <button class="md:hidden p-2 rounded-lg hover:bg-base-200 transition-colors" phx-click={JS.toggle(to: "#mobile-menu")}>
            <.icon name="hero-bars-3" class="size-6" />
          </button>
        </div>
        
        <!-- Mobile Menu -->
        <div id="mobile-menu" class="hidden md:hidden mt-4 pb-4 border-t border-base-300">
          <div class="flex flex-col gap-4 pt-4">
            <.link navigate={~p"/#features"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Features</.link>
            <.link navigate={~p"/models"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Models</.link>
            <.link navigate={~p"/models/ranking"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Rankings</.link>
            <.link navigate={~p"/#docs"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Documentation</.link>
            <.link navigate={~p"/#pricing"} class="text-base-content/70 hover:text-base-content transition-colors py-2">Pricing</.link>
            <div class="flex flex-col gap-3 pt-2">
              <.button navigate={~p"/playground"} class="btn-enhanced h-12 flex items-center justify-center">Playground</.button>
              <.button navigate={~p"/models"} variant="primary" class="btn-enhanced h-12 flex items-center justify-center">Get Started</.button>
            </div>
          </div>
        </div>
      </div>
    </nav>

    <!-- Hero Section -->
    <section class="relative overflow-hidden bg-gradient-to-br from-base-100 via-base-200 to-base-300 min-h-screen flex items-center">
      <!-- Animated Background Pattern -->
      <div class="absolute inset-0 opacity-30">
        <div class="absolute inset-0 bg-[url('data:image/svg+xml,%3Csvg%20width%3D%2260%22%20height%3D%2260%22%20viewBox%3D%220%200%2060%2060%22%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%3E%3Cg%20fill%3D%22none%22%20fill-rule%3D%22evenodd%22%3E%3Cg%20fill%3D%22%239C92AC%22%20fill-opacity%3D%220.05%22%3E%3Ccircle%20cx%3D%2230%22%20cy%3D%2230%22%20r%3D%224%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E')] animate-pulse"></div>
      </div>
      
      <!-- Floating Geometric Shapes -->
      <div class="absolute top-20 left-10 w-20 h-20 bg-gradient-to-br from-yellow-400/20 to-amber-500/20 rounded-full blur-xl animate-float"></div>
      <div class="absolute top-40 right-20 w-32 h-32 bg-gradient-to-br from-amber-500/20 to-orange-500/20 rounded-full blur-2xl animate-float delay-1000"></div>
      <div class="absolute bottom-20 left-1/4 w-24 h-24 bg-gradient-to-br from-orange-400/20 to-red-500/20 rounded-full blur-xl animate-float delay-500"></div>
      <div class="absolute top-1/2 right-1/3 w-16 h-16 bg-gradient-to-br from-yellow-300/30 to-amber-400/30 rounded-full blur-lg animate-float delay-700"></div>
      <div class="absolute bottom-1/3 right-10 w-28 h-28 bg-gradient-to-br from-amber-400/15 to-orange-500/15 rounded-full blur-2xl animate-float delay-300"></div>
      
      <!-- Glass Morphism Overlay -->
      <div class="absolute inset-0 bg-gradient-to-t from-base-100/50 via-transparent to-base-100/30"></div>
      
      <div class="relative mx-auto max-w-7xl px-6 py-20 lg:py-32 z-10">
        <div class="text-center">
          <!-- Animated Badge -->
          <div class="inline-flex items-center gap-3 mb-8 px-6 py-3 rounded-full bg-gradient-to-r from-yellow-400/10 to-amber-500/10 border border-yellow-400/30 backdrop-blur-sm animate-fade-in-up">
            <span class="text-3xl animate-bounce">🐝</span>
            <span class="text-sm font-semibold bg-gradient-to-r from-yellow-600 to-amber-600 bg-clip-text text-transparent">Where Ideas Begin to Dream</span>
          </div>
          
          <!-- Main Heading with Enhanced Typography -->
          <h1 class="text-6xl lg:text-8xl font-black mb-8 leading-[0.9] tracking-tight">
            <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent animate-gradient-x">
              Dream Bees
            </span>
            <br>
            <span class="bg-gradient-to-r from-orange-500 via-red-500 to-pink-500 bg-clip-text text-transparent animate-gradient-x delay-500">
              Art
            </span>
          </h1>
          
          <!-- Enhanced Subtitle -->
          <p class="text-xl lg:text-3xl text-base-content/80 mb-12 max-w-4xl mx-auto leading-relaxed font-light">
            The unified platform for AI model hosting and downloads.
            <br>
            <span class="font-bold bg-gradient-to-r from-yellow-600 to-amber-600 bg-clip-text text-transparent">
              Download, deploy, and use the world's best AI models.
            </span>
          </p>
          
          <!-- Enhanced CTA Buttons -->
          <div class="flex flex-col sm:flex-row gap-6 justify-center items-center mb-16">
            <.button navigate={~p"/models"} variant="primary" class="text-lg px-10 py-5 rounded-2xl shadow-2xl hover:shadow-yellow-500/25 transition-all duration-300 transform hover:scale-105 min-w-[200px] h-14 flex items-center justify-center">
              <span class="flex items-center gap-3">
                <span class="relative">
                  Browse Models
                  <span class="absolute -top-1 -right-1 w-2 h-2 bg-white rounded-full animate-ping"></span>
                </span>
                <.icon name="hero-arrow-right" class="size-6 group-hover:translate-x-1 transition-transform duration-300" />
              </span>
            </.button>
            <.button navigate={~p"/playground"} class="text-lg px-10 py-5 rounded-2xl border-2 border-base-content/20 hover:border-yellow-500/50 transition-all duration-300 transform hover:scale-105 backdrop-blur-sm min-w-[200px] h-14 flex items-center justify-center">
              <span class="flex items-center gap-3">
                Try Demo
                <.icon name="hero-play" class="size-6 group-hover:scale-110 transition-transform duration-300" />
              </span>
            </.button>
          </div>
          
          <!-- Enhanced Trust Indicators -->
          <div class="relative">
            <div class="absolute inset-0 bg-gradient-to-r from-transparent via-base-content/5 to-transparent blur-sm"></div>
            <div class="relative flex flex-wrap justify-center items-center gap-8 opacity-70">
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-green-500 rounded-full animate-pulse"></div>
                <span class="text-sm font-semibold">OpenAI DALL-E</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-blue-500 rounded-full animate-pulse delay-200"></div>
                <span class="text-sm font-semibold">Stability AI</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-purple-500 rounded-full animate-pulse delay-500"></div>
                <span class="text-sm font-semibold">Midjourney</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-orange-500 rounded-full animate-pulse delay-700"></div>
                <span class="text-sm font-semibold">Playground AI</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-gradient-to-r from-yellow-400/20 to-amber-500/20 border border-yellow-400/30">
                <span class="text-sm font-bold bg-gradient-to-r from-yellow-600 to-amber-600 bg-clip-text text-transparent">+ More</span>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <!-- Scroll Indicator -->
      <div class="absolute bottom-8 left-1/2 transform -translate-x-1/2 animate-bounce">
        <div class="w-6 h-10 border-2 border-base-content/30 rounded-full flex justify-center">
          <div class="w-1 h-3 bg-base-content/50 rounded-full mt-2 animate-pulse"></div>
        </div>
      </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-32 bg-gradient-to-b from-base-100 to-base-200 relative overflow-hidden">
      <!-- Background Elements -->
      <div class="absolute top-0 left-0 w-full h-full">
        <div class="absolute top-20 left-1/4 w-64 h-64 bg-gradient-to-br from-yellow-400/5 to-amber-500/5 rounded-full blur-3xl"></div>
        <div class="absolute bottom-20 right-1/4 w-80 h-80 bg-gradient-to-br from-blue-400/5 to-purple-500/5 rounded-full blur-3xl"></div>
        <div class="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-96 h-96 bg-gradient-to-br from-green-400/3 to-emerald-500/3 rounded-full blur-3xl"></div>
      </div>
      
      <div class="relative mx-auto max-w-7xl px-6">
        <div class="text-center mb-20">
          <div class="inline-flex items-center gap-2 mb-6 px-4 py-2 rounded-full bg-gradient-to-r from-yellow-400/10 to-amber-500/10 border border-yellow-400/20">
            <span class="text-yellow-600">✨</span>
            <span class="text-sm font-semibold text-yellow-600">Features</span>
          </div>
          <h2 class="text-4xl lg:text-6xl font-black mb-6 leading-tight">
            <span class="bg-gradient-to-r from-base-content to-base-content/70 bg-clip-text text-transparent">
              Why Choose
            </span>
            <br>
            <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
              Dream Bees Art?
            </span>
          </h2>
          <p class="text-xl lg:text-2xl text-base-content/70 max-w-3xl mx-auto leading-relaxed">
            We've simplified AI image generation by bringing together the world's best models under one unified, powerful API.
          </p>
        </div>
        
        <div class="grid gap-10 md:grid-cols-3 items-stretch">
          <!-- Feature Card 1 -->
          <div class="group relative p-10 rounded-3xl bg-gradient-to-br from-base-200 to-base-300 hover:from-base-300 hover:to-base-400 transition-all duration-700 hover:shadow-2xl hover:-translate-y-3 card-hover border border-base-content/5">
            <!-- Glass Morphism Overlay -->
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-yellow-400/5 to-amber-500/5 opacity-0 group-hover:opacity-100 transition-opacity duration-700 backdrop-blur-sm"></div>
            <div class="absolute inset-0 rounded-3xl border border-yellow-400/20 opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-transparent via-yellow-400/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            
            <div class="relative z-10">
              <!-- Enhanced Icon -->
              <div class="relative mb-8">
                <div class="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-gradient-to-br from-yellow-400 to-amber-500 mb-6 group-hover:scale-110 group-hover:rotate-3 transition-all duration-500 shadow-xl">
                  <.icon name="hero-sparkles" class="size-8 text-white group-hover:animate-pulse" />
                </div>
                <div class="absolute -top-2 -right-2 w-6 h-6 bg-gradient-to-br from-yellow-300 to-amber-400 rounded-full opacity-0 group-hover:opacity-100 group-hover:animate-ping transition-all duration-500"></div>
              </div>
              
              <h3 class="text-2xl font-black mb-4 group-hover:text-yellow-600 dark:group-hover:text-yellow-400 transition-colors duration-500">
                Model Library
              </h3>
              <p class="text-base-content/70 leading-relaxed text-lg">
                Access a curated collection of AI models across multiple frameworks including PyTorch, TensorFlow, ONNX, and Hugging Face.
              </p>
              
              <!-- Feature List -->
              <div class="mt-6 space-y-2">
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-yellow-500 rounded-full"></div>
                  <span>Multiple Frameworks</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-yellow-500 rounded-full"></div>
                  <span>Version Management</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-yellow-500 rounded-full"></div>
                  <span>Fast Downloads</span>
                </div>
              </div>
            </div>
          </div>
          
          <!-- Feature Card 2 -->
          <div class="group relative p-10 rounded-3xl bg-gradient-to-br from-base-200 to-base-300 hover:from-base-300 hover:to-base-400 transition-all duration-700 hover:shadow-2xl hover:-translate-y-3 card-hover border border-base-content/5">
            <!-- Glass Morphism Overlay -->
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-blue-400/5 to-purple-500/5 opacity-0 group-hover:opacity-100 transition-opacity duration-700 backdrop-blur-sm"></div>
            <div class="absolute inset-0 rounded-3xl border border-blue-400/20 opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-transparent via-blue-400/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            
            <div class="relative z-10">
              <!-- Enhanced Icon -->
              <div class="relative mb-8">
                <div class="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-gradient-to-br from-blue-400 to-purple-500 mb-6 group-hover:scale-110 group-hover:-rotate-3 transition-all duration-500 shadow-xl">
                  <.icon name="hero-cog-6-tooth" class="size-8 text-white group-hover:rotate-180 transition-transform duration-700" />
                </div>
                <div class="absolute -top-2 -right-2 w-6 h-6 bg-gradient-to-br from-blue-300 to-purple-400 rounded-full opacity-0 group-hover:opacity-100 group-hover:animate-ping transition-all duration-500"></div>
              </div>
              
              <h3 class="text-2xl font-black mb-4 group-hover:text-blue-600 dark:group-hover:text-blue-400 transition-colors duration-500">
                Easy Downloads
              </h3>
              <p class="text-base-content/70 leading-relaxed text-lg">
                Download models with a single click. Get all files, documentation, and examples in organized packages ready for deployment.
              </p>
              
              <!-- Feature List -->
              <div class="mt-6 space-y-2">
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-blue-500 rounded-full"></div>
                  <span>One-Click Download</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-blue-500 rounded-full"></div>
                  <span>Complete Packages</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-blue-500 rounded-full"></div>
                  <span>Documentation Included</span>
                </div>
              </div>
            </div>
          </div>
          
          <!-- Feature Card 3 -->
          <div class="group relative p-10 rounded-3xl bg-gradient-to-br from-base-200 to-base-300 hover:from-base-300 hover:to-base-400 transition-all duration-700 hover:shadow-2xl hover:-translate-y-3 card-hover border border-base-content/5">
            <!-- Glass Morphism Overlay -->
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-green-400/5 to-emerald-500/5 opacity-0 group-hover:opacity-100 transition-opacity duration-700 backdrop-blur-sm"></div>
            <div class="absolute inset-0 rounded-3xl border border-green-400/20 opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            <div class="absolute inset-0 rounded-3xl bg-gradient-to-br from-transparent via-green-400/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-700"></div>
            
            <div class="relative z-10">
              <!-- Enhanced Icon -->
              <div class="relative mb-8">
                <div class="inline-flex items-center justify-center w-16 h-16 rounded-2xl bg-gradient-to-br from-green-400 to-emerald-500 mb-6 group-hover:scale-110 group-hover:rotate-3 transition-all duration-500 shadow-xl">
                  <.icon name="hero-shield-check" class="size-8 text-white group-hover:animate-bounce" />
                </div>
                <div class="absolute -top-2 -right-2 w-6 h-6 bg-gradient-to-br from-green-300 to-emerald-400 rounded-full opacity-0 group-hover:opacity-100 group-hover:animate-ping transition-all duration-500"></div>
              </div>
              
              <h3 class="text-2xl font-black mb-4 group-hover:text-green-600 dark:group-hover:text-green-400 transition-colors duration-500">
                Free & Open
              </h3>
              <p class="text-base-content/70 leading-relaxed text-lg">
                All models are free to download and use. Open source models with clear licensing and community support.
              </p>
              
              <!-- Feature List -->
              <div class="mt-6 space-y-2">
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-green-500 rounded-full"></div>
                  <span>Free Downloads</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-green-500 rounded-full"></div>
                  <span>Open Source</span>
                </div>
                <div class="flex items-center gap-2 text-sm text-base-content/60">
                  <div class="w-1.5 h-1.5 bg-green-500 rounded-full"></div>
                  <span>Community Driven</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Code Example & CTA Section -->
    <section id="docs" class="py-32 bg-gradient-to-b from-base-200 to-base-300 relative overflow-hidden">
      <!-- Background Elements -->
      <div class="absolute top-0 left-0 w-full h-full">
        <div class="absolute top-1/4 left-1/4 w-96 h-96 bg-gradient-to-br from-blue-400/5 to-purple-500/5 rounded-full blur-3xl"></div>
        <div class="absolute bottom-1/4 right-1/4 w-80 h-80 bg-gradient-to-br from-yellow-400/5 to-amber-500/5 rounded-full blur-3xl"></div>
      </div>
      
      <div class="relative mx-auto max-w-7xl px-6">
        <div class="grid gap-16 lg:grid-cols-2 items-center">
          <div class="space-y-8">
            <div class="space-y-6">
              <div class="inline-flex items-center gap-2 mb-6 px-4 py-2 rounded-full bg-gradient-to-r from-blue-400/10 to-purple-500/10 border border-blue-400/20">
                <span class="text-blue-600">🚀</span>
                <span class="text-sm font-semibold text-blue-600">Quick Start</span>
              </div>
              
              <h2 class="text-4xl lg:text-6xl font-black leading-tight">
                <span class="bg-gradient-to-r from-base-content to-base-content/70 bg-clip-text text-transparent">
                  Download
                </span>
                <br>
                <span class="bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500 bg-clip-text text-transparent">
                  & Deploy
                </span>
              </h2>
              
              <p class="text-xl lg:text-2xl text-base-content/70 leading-relaxed">
                Download AI models with a single command. Get complete packages with documentation, 
                examples, and everything you need to deploy.
              </p>
            </div>
            
            <div class="space-y-6">
              <div class="flex items-center gap-4 p-4 rounded-xl bg-gradient-to-r from-green-50 to-emerald-50 dark:from-green-900/20 dark:to-emerald-900/20 border border-green-200/50 dark:border-green-800/50">
                <div class="flex-shrink-0 w-8 h-8 rounded-full bg-gradient-to-r from-green-500 to-emerald-500 flex items-center justify-center">
                  <.icon name="hero-check" class="size-5 text-white" />
                </div>
                <span class="font-semibold text-green-800 dark:text-green-200">One-click model downloads</span>
              </div>
              
              <div class="flex items-center gap-4 p-4 rounded-xl bg-gradient-to-r from-blue-50 to-indigo-50 dark:from-blue-900/20 dark:to-indigo-900/20 border border-blue-200/50 dark:border-blue-800/50">
                <div class="flex-shrink-0 w-8 h-8 rounded-full bg-gradient-to-r from-blue-500 to-indigo-500 flex items-center justify-center">
                  <.icon name="hero-check" class="size-5 text-white" />
                </div>
                <span class="font-semibold text-blue-800 dark:text-blue-200">Complete model packages</span>
              </div>
              
              <div class="flex items-center gap-4 p-4 rounded-xl bg-gradient-to-r from-purple-50 to-pink-50 dark:from-purple-900/20 dark:to-pink-900/20 border border-purple-200/50 dark:border-purple-800/50">
                <div class="flex-shrink-0 w-8 h-8 rounded-full bg-gradient-to-r from-purple-500 to-pink-500 flex items-center justify-center">
                  <.icon name="hero-check" class="size-5 text-white" />
                </div>
                <span class="font-semibold text-purple-800 dark:text-purple-200">Documentation and examples included</span>
              </div>
            </div>
            
            <div class="flex flex-col sm:flex-row gap-4 items-center">
              <.button navigate={~p"/models"} variant="primary" class="text-lg px-10 py-5 rounded-2xl shadow-2xl hover:shadow-blue-500/25 transition-all duration-300 transform hover:scale-105 btn-glow min-w-[200px] h-14 flex items-center justify-center">
                <span class="flex items-center gap-3">
                  Browse All Models
                  <.icon name="hero-arrow-right" class="size-6" />
                </span>
              </.button>
              <a href="#features" class="btn btn-outline text-lg px-10 py-5 rounded-2xl border-2 border-base-content/20 hover:border-blue-500/50 transition-all duration-300 transform hover:scale-105 backdrop-blur-sm min-w-[200px] h-14 flex items-center justify-center">
                Learn More
              </a>
            </div>
          </div>
          
          <div class="relative">
            <!-- Enhanced Code Block -->
            <div class="relative bg-gradient-to-br from-base-300 to-base-400 rounded-3xl p-8 shadow-2xl border border-base-content/10 code-block">
              <!-- Terminal Header -->
              <div class="flex items-center gap-3 mb-6">
                <div class="flex gap-2">
                  <div class="w-4 h-4 rounded-full bg-red-500 animate-pulse"></div>
                  <div class="w-4 h-4 rounded-full bg-yellow-500 animate-pulse delay-100"></div>
                  <div class="w-4 h-4 rounded-full bg-green-500 animate-pulse delay-200"></div>
                </div>
                <span class="ml-4 text-sm text-base-content/50 font-mono font-semibold">Terminal</span>
                <div class="ml-auto flex gap-2">
                  <div class="w-3 h-3 rounded-full bg-base-content/20"></div>
                  <div class="w-3 h-3 rounded-full bg-base-content/20"></div>
                  <div class="w-3 h-3 rounded-full bg-base-content/20"></div>
                </div>
              </div>
              
              <!-- Code Content -->
              <div class="relative">
                <pre class="bg-gradient-to-br from-base-100 to-base-200 rounded-2xl p-6 text-sm overflow-x-auto font-mono shadow-inner border border-base-content/5"><code class="text-green-600 dark:text-green-400 leading-relaxed">{@curl_snippet}</code></pre>
                
                <!-- Copy Button -->
                <button class="absolute top-2 right-2 p-2 rounded-lg bg-base-200/80 hover:bg-base-200 transition-colors backdrop-blur-sm">
                  <.icon name="hero-clipboard" class="size-4 text-base-content/60" />
                </button>
              </div>
              
              <!-- Decorative Elements -->
              <div class="absolute top-0 right-0 w-40 h-40 bg-gradient-to-br from-yellow-400/10 to-amber-500/10 rounded-full blur-3xl"></div>
              <div class="absolute bottom-0 left-0 w-32 h-32 bg-gradient-to-tr from-blue-400/10 to-purple-500/10 rounded-full blur-2xl"></div>
            </div>
            
            <!-- Floating Elements -->
            <div class="absolute -top-6 -right-6 w-12 h-12 rounded-2xl bg-gradient-to-r from-yellow-400 to-amber-500 flex items-center justify-center animate-glow shadow-xl">
              <span class="text-white text-lg">✨</span>
            </div>
            <div class="absolute -bottom-4 -left-4 w-20 h-20 bg-gradient-to-tr from-blue-400/20 to-purple-500/20 rounded-full blur-xl"></div>
            <div class="absolute top-1/2 -left-8 w-16 h-16 bg-gradient-to-br from-green-400/15 to-emerald-500/15 rounded-full blur-2xl animate-float"></div>
          </div>
        </div>
      </div>
    </section>

    <!-- Playground CTA Section -->
    <section class="py-32 bg-gradient-to-br from-yellow-400/5 via-amber-500/10 to-orange-500/5 relative overflow-hidden">
      <!-- Background Elements -->
      <div class="absolute top-0 left-0 w-full h-full">
        <div class="absolute top-1/4 left-1/4 w-80 h-80 bg-gradient-to-br from-yellow-400/10 to-amber-500/10 rounded-full blur-3xl animate-float"></div>
        <div class="absolute bottom-1/4 right-1/4 w-96 h-96 bg-gradient-to-br from-orange-400/10 to-red-500/10 rounded-full blur-3xl animate-float delay-1000"></div>
        <div class="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-64 h-64 bg-gradient-to-br from-amber-400/15 to-yellow-500/15 rounded-full blur-2xl animate-float delay-500"></div>
      </div>
      
      <div class="relative mx-auto max-w-5xl px-6 text-center">
        <div class="space-y-8">
          <!-- Animated Icon -->
          <div class="inline-flex items-center justify-center w-20 h-20 rounded-3xl bg-gradient-to-br from-yellow-400 to-amber-500 mb-8 animate-glow shadow-2xl">
            <.icon name="hero-play" class="size-10 text-white animate-pulse" />
          </div>
          
          <!-- Enhanced Heading -->
          <h2 class="text-4xl lg:text-6xl font-black leading-tight">
            <span class="bg-gradient-to-r from-yellow-500 via-amber-500 to-orange-500 bg-clip-text text-transparent">
              Try It Live
            </span>
          </h2>
          
          <!-- Enhanced Description -->
          <p class="text-xl lg:text-2xl text-base-content/70 mb-12 leading-relaxed max-w-3xl mx-auto">
            Experiment with different prompts, models, and parameters in our interactive playground. 
            <br>
            <span class="font-semibold text-base-content">
              See results instantly and copy the code to integrate into your app.
            </span>
          </p>
          
          <!-- Enhanced CTA Buttons -->
          <div class="flex flex-col sm:flex-row gap-6 justify-center items-center">
            <.button navigate={~p"/playground"} variant="primary" class="text-lg px-12 py-6 rounded-2xl shadow-2xl hover:shadow-yellow-500/25 transition-all duration-300 transform hover:scale-105 btn-glow min-w-[220px] h-16 flex items-center justify-center">
              <span class="flex items-center gap-3">
                <span class="relative">
                  Open Playground
                  <span class="absolute -top-1 -right-1 w-2 h-2 bg-white rounded-full animate-ping"></span>
                </span>
                <.icon name="hero-arrow-right" class="size-6 group-hover:translate-x-1 transition-transform duration-300" />
              </span>
            </.button>
            
            <a href="#features" class="btn btn-outline text-lg px-12 py-6 rounded-2xl border-2 border-base-content/20 hover:border-yellow-500/50 transition-all duration-300 transform hover:scale-105 backdrop-blur-sm min-w-[220px] h-16 flex items-center justify-center">
              <span class="flex items-center gap-3">
                Learn More
                <.icon name="hero-information-circle" class="size-6" />
              </span>
            </a>
          </div>
          
          <!-- Trust Indicators -->
          <div class="mt-16 pt-8 border-t border-base-content/10">
            <p class="text-sm text-base-content/50 mb-6">Trusted by developers worldwide</p>
            <div class="flex flex-wrap justify-center items-center gap-8 opacity-60">
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-green-500 rounded-full animate-pulse"></div>
                <span class="text-sm font-semibold">10K+ Developers</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-blue-500 rounded-full animate-pulse delay-200"></div>
                <span class="text-sm font-semibold">1M+ API Calls</span>
              </div>
              <div class="flex items-center gap-2 px-4 py-2 rounded-full bg-base-200/50 backdrop-blur-sm">
                <div class="w-2 h-2 bg-purple-500 rounded-full animate-pulse delay-500"></div>
                <span class="text-sm font-semibold">99.9% Uptime</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Footer -->
    <footer class="bg-base-300 py-12">
      <div class="mx-auto max-w-7xl px-6">
        <div class="grid gap-8 md:grid-cols-4">
          <div class="md:col-span-2">
            <div class="flex items-center gap-3 mb-4">
              <span class="inline-flex items-center justify-center size-8 rounded-full bg-gradient-to-r from-yellow-400 to-amber-500 text-white text-sm font-bold">🐝</span>
              <span class="text-xl font-bold bg-gradient-to-r from-yellow-500 to-amber-500 bg-clip-text text-transparent">Dream Bees Art</span>
            </div>
            <p class="text-base-content/70 mb-4 max-w-md">
              The unified API for AI image generation. Bringing together the world's best models under one roof.
            </p>
          </div>
          
          <div>
            <h3 class="font-semibold mb-4">Product</h3>
            <ul class="space-y-2 text-base-content/70">
              <li><a href="#features" class="hover:text-base-content transition-colors">Features</a></li>
              <li><a href="/models" class="hover:text-base-content transition-colors">Models</a></li>
              <li><a href="/playground" class="hover:text-base-content transition-colors">Playground</a></li>
              <li><a href="#pricing" class="hover:text-base-content transition-colors">Pricing</a></li>
            </ul>
          </div>
          
          <div>
            <h3 class="font-semibold mb-4">Resources</h3>
            <ul class="space-y-2 text-base-content/70">
              <li><a href="#docs" class="hover:text-base-content transition-colors">Documentation</a></li>
              <li><a href="#" class="hover:text-base-content transition-colors">API Reference</a></li>
              <li><a href="#" class="hover:text-base-content transition-colors">Support</a></li>
              <li><a href="#" class="hover:text-base-content transition-colors">Status</a></li>
            </ul>
          </div>
        </div>
        
        <div class="border-t border-base-content/10 mt-12 pt-8 flex flex-col md:flex-row justify-between items-center">
          <p class="text-base-content/50 text-sm">© 2024 Dream Bees Art. All rights reserved.</p>
          <div class="flex gap-6 mt-4 md:mt-0">
            <a href="#" class="text-base-content/50 hover:text-base-content transition-colors">Privacy</a>
            <a href="#" class="text-base-content/50 hover:text-base-content transition-colors">Terms</a>
          </div>
        </div>
      </div>
    </footer>
    """
  end
end