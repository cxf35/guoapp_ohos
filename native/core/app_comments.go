package core

import (
	"context"
	"errors"
	"time"
)

func (engine *nativeEngine) nativeComments(ctx context.Context, drama LibraryDrama) (any, error) {
	source, sourceID, valid := SplitProviderDramaID(drama.ID)
	if !valid {
		return nil, errors.New("剧集信息无效")
	}
	p, ok := engine.downloader.provider(source)
	if !ok {
		return nil, errors.New("请选择有效站源")
	}
	provider, ok := providerAs[CommentProvider](p)
	if !ok {
		return CommentPage{Items: []CommentItem{}}, nil
	}
	workCtx, cancel := context.WithTimeout(ctx, 20*time.Second)
	defer cancel()
	return provider.Comments(workCtx, sourceID)
}