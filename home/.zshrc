# Dựa trên https://github.com/ThePrimeagen/.dotfiles (zsh/.zshrc)

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

source $ZSH/oh-my-zsh.sh

source ~/.zsh_profile

# Tạo nhanh project Maven Java 25: newjava <artifactId> [groupId]
newjava() {
  if [[ -z "$1" ]]; then
    echo "Usage: newjava <artifactId> [groupId=com.example]"; return 1
  fi
  if [[ -e "$1" ]]; then
    echo "Thư mục '$1' đã tồn tại"; return 1
  fi
  mvn -q -B archetype:generate -DinteractiveMode=false \
    -DarchetypeGroupId=org.apache.maven.archetypes \
    -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.5 \
    -DgroupId="${2:-com.example}" -DartifactId="$1" \
  && sed -i 's|<maven.compiler.release>17<|<maven.compiler.release>25<|' "$1/pom.xml" \
  && echo "✅ Đã tạo project '$1' (Java 25) — cd $1 && mvn test"
}

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
