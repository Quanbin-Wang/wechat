from flask import Flask, render_template, request, jsonify

app = Flask(__name__)

# ① 初始化带头像的系统消息
board = [{"txt": "欢迎来到微信！", "avatar": "🤖"}]


@app.route("/")
def home():
    return render_template("index.html")


@app.route("/msg", methods=["POST"])
def add_msg():
    data = request.get_json()
    # 保险：如果前端没给头像，用随机emoji
    if not data.get("avatar"):
        data["avatar"] = "😀"
    board.append(data)
    return jsonify({"ok": True})


@app.route("/msg", methods=["GET"])
def get_msg():
    return jsonify(board)


@app.route("/msg", methods=["DELETE"])
def clear_msg():
    board.clear()
    # 清空后再放一条带头像的系统消息
    board.append({"txt": "聊天室已清空，快来发言吧！", "avatar": "🗑️"})
    return jsonify({"ok": True})


if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5002, debug=False)
