# This module contains all the config needed to be a llama (LLM) server
# A LLAMA? HE'S SUPPOSED TO BE DEAD!
{lib, ...}:{

  # https://search.nixos.org/options?channel=unstable&query=llama-cpp&type=options#show=option%253Aservices.llama-cpp.settings
  services.llama-cpp = {
    enable = true;
    openFirewall = true;
    settings = {
      port = 9931;
      # model = "/mnt/llms/Foo3.6-27B-UD-Q4_K_XL.gguf";
      hf-repo = "ggml-org/Qwen4-35B-A3B-GGUF";
      # ht-token = lib.readFile "/home/witt/huggingface.token";
      metrics = true;
    };
  };

  networking.firewall = {
    allowedTCPPorts = [
      9931
      # ${config.services.llama-cpp.settings.port};
    ];
  };
}
