package core

import (
	"context"
	"testing"
)

func TestModuleCommentsCapability(t *testing.T) {
	directory := writeTestModule(t, `{"id":"commenttest","name":"评论测试","runtime":"js","api":1,"adult":false,"capabilities":["comments"]}`, `
module.exports = {
  comments: function(sourceId) {
    if (sourceId !== "7703101760809749528") throw new Error("bad id");
    return {
      total: 2112,
      items: [
        { id: "1", user: "明月", content: "好看", likes: "1298", rating: 10, time: 1793597525 },
        { id: "2", user: "叶秋", content: "第二季", likes: "726", rating: 12 },
      ],
    };
  },
};
`)
	module, err := readModule(directory)
	if err != nil {
		t.Fatal(err)
	}
	provider, ok := providerAs[CommentProvider](module.provider(&moduleTestHost{}))
	if !ok {
		t.Fatal("comments capability missing")
	}
	page, err := provider.Comments(context.Background(), "7703101760809749528")
	if err != nil {
		t.Fatal(err)
	}
	if page.Total != 2112 || len(page.Items) != 2 {
		t.Fatalf("page = %+v", page)
	}
	if page.Items[0].User != "明月" || page.Items[0].Likes != "1298" || page.Items[0].Rating != 10 || page.Items[0].Time != 1793597525 {
		t.Fatalf("first comment = %+v", page.Items[0])
	}
	if page.Items[1].Likes != "726" || page.Items[1].Rating != 10 {
		t.Fatalf("second comment = %+v", page.Items[1])
	}
}